r"""
Pull individual files out of Elden Ring's sound archives (sd.bhd / sd.bdt).

I wrote this because UXM Selective Unpack would list the voice files but never
actually write them to disk on my machine. The archive format is the same
BHD5/BDT pair the rest of the game uses: the .bhd header is RSA-encrypted, and
file contents in the .bdt are partly AES-encrypted. The public keys ship inside
UXM's executable, so this script borrows them from there instead of carrying
its own copy.

Nothing in the game folder is modified. Standard library only.

Usage:
    python scripts/extract_sd.py --game "<...>\ELDEN RING\Game" ^
        --uxm "<...>\UXM Selective Unpack.exe" --out dumps\sd ^
        /enus/vc800.bnk /enus/wem/18/189725153.wem

    python scripts/extract_sd.py --game ... --uxm ... --out dumps\sd --from-file paths.txt

Paths are the archive-internal ones, exactly as they appear in UXM's
EldenRingDictionary.txt. If you run this from Git Bash, set MSYS_NO_PATHCONV=1
or the leading slashes get rewritten into Windows paths.
"""

import argparse
import base64
import os
import re
import struct
import sys

ARCHIVES = ("sd/sd", "sd/sd_dlc02")


# --- AES-128 ECB decryption, just enough to avoid a third-party dependency ---


def _gf_mul(a, b):
    """Multiply two bytes in AES's finite field."""
    product = 0
    for _ in range(8):
        if b & 1:
            product ^= a
        carry = a & 0x80
        a = (a << 1) & 0xFF
        if carry:
            a ^= 0x1B
        b >>= 1
    return product


def _build_sbox():
    def rotl(value, shift):
        return ((value << shift) | (value >> (8 - shift))) & 0xFF

    sbox = [0] * 256
    p = q = 1
    while True:
        p = p ^ ((p << 1) & 0xFF) ^ (0x1B if p & 0x80 else 0)
        q ^= q << 1
        q ^= q << 2
        q ^= q << 4
        q &= 0xFF
        if q & 0x80:
            q ^= 0x09
        sbox[p] = q ^ rotl(q, 1) ^ rotl(q, 2) ^ rotl(q, 3) ^ rotl(q, 4) ^ 0x63
        if p == 1:
            break
    sbox[0] = 0x63
    return sbox


SBOX = _build_sbox()
INV_SBOX = [0] * 256
for _index, _value in enumerate(SBOX):
    INV_SBOX[_value] = _index

MUL9 = [_gf_mul(i, 9) for i in range(256)]
MUL11 = [_gf_mul(i, 11) for i in range(256)]
MUL13 = [_gf_mul(i, 13) for i in range(256)]
MUL14 = [_gf_mul(i, 14) for i in range(256)]

# Where each byte of the state comes from when undoing ShiftRows.
INV_SHIFT_ROWS = [0, 13, 10, 7, 4, 1, 14, 11, 8, 5, 2, 15, 12, 9, 6, 3]


class Aes128:
    def __init__(self, key):
        words = [list(key[i : i + 4]) for i in range(0, 16, 4)]
        rcon = 1
        for i in range(4, 44):
            temp = list(words[i - 1])
            if i % 4 == 0:
                temp = [SBOX[b] for b in temp[1:] + temp[:1]]
                temp[0] ^= rcon
                rcon = _gf_mul(rcon, 2)
            words.append([words[i - 4][j] ^ temp[j] for j in range(4)])
        self.round_keys = [
            [byte for word in words[r * 4 : r * 4 + 4] for byte in word]
            for r in range(11)
        ]

    def _decrypt_block(self, block):
        state = [block[i] ^ self.round_keys[10][i] for i in range(16)]
        for round_number in range(9, -1, -1):
            state = [state[i] for i in INV_SHIFT_ROWS]
            state = [
                INV_SBOX[b] ^ k
                for b, k in zip(state, self.round_keys[round_number], strict=True)
            ]
            if round_number:
                mixed = []
                for col in range(0, 16, 4):
                    a, b, c, d = state[col : col + 4]
                    mixed += [
                        MUL14[a] ^ MUL11[b] ^ MUL13[c] ^ MUL9[d],
                        MUL9[a] ^ MUL14[b] ^ MUL11[c] ^ MUL13[d],
                        MUL13[a] ^ MUL9[b] ^ MUL14[c] ^ MUL11[d],
                        MUL11[a] ^ MUL13[b] ^ MUL9[c] ^ MUL14[d],
                    ]
                state = mixed
        return bytes(state)

    def decrypt(self, data):
        return b"".join(
            self._decrypt_block(data[i : i + 16]) for i in range(0, len(data), 16)
        )


# Known-answer check from FIPS-197, so a typo above can't silently corrupt audio.
_FIPS_CIPHERTEXT = bytes.fromhex("69c4e0d86a7b0430d8cdb78070b4c55a")
_FIPS_PLAINTEXT = bytes.fromhex("00112233445566778899aabbccddeeff")
if Aes128(bytes(range(16))).decrypt(_FIPS_CIPHERTEXT) != _FIPS_PLAINTEXT:
    raise RuntimeError("AES self-test failed")


def load_rsa_keys(uxm_exe):
    """Find every PEM public key embedded in UXM and return (modulus, exponent) pairs."""
    with open(uxm_exe, "rb") as f:
        text = f.read().decode("utf-16-le", errors="ignore")
    pems = re.findall(
        r"-----BEGIN RSA PUBLIC KEY-----(.*?)-----END RSA PUBLIC KEY-----",
        text,
        re.DOTALL,
    )
    keys = []
    for pem in pems:
        try:
            keys.append(_parse_pkcs1(base64.b64decode(re.sub(r"\s+", "", pem))))
        except (ValueError, IndexError):
            continue
    return keys


def _parse_pkcs1(der):
    def header(i):
        length = der[i + 1]
        i += 2
        if length & 0x80:
            n = length & 0x7F
            length = int.from_bytes(der[i : i + n], "big")
            i += n
        return length, i

    _, i = header(0)
    length, i = header(i)
    modulus = int.from_bytes(der[i : i + length], "big")
    i += length
    length, i = header(i)
    exponent = int.from_bytes(der[i : i + length], "big")
    return modulus, exponent


def rsa_public_decrypt(data, modulus, exponent):
    """Each key-sized block decrypts to one byte less. Returns b'' if the key is wrong."""
    size = (modulus.bit_length() + 7) // 8
    out = bytearray()
    for i in range(0, len(data), size):
        value = pow(int.from_bytes(data[i : i + size], "big"), exponent, modulus)
        if value.bit_length() > (size - 1) * 8:
            return b""
        out += value.to_bytes(size - 1, "big")
    return bytes(out)


def path_hash(path):
    """Elden Ring's 64-bit file name hash."""
    h = 0
    for ch in path.lower():
        h = (h * 0x85 + ord(ch)) & 0xFFFFFFFFFFFFFFFF
    return h


def read_header(bhd_path, keys):
    with open(bhd_path, "rb") as f:
        encrypted = f.read()
    for modulus, exponent in keys:
        size = (modulus.bit_length() + 7) // 8
        if rsa_public_decrypt(encrypted[:size], modulus, exponent)[:4] == b"BHD5":
            return rsa_public_decrypt(encrypted, modulus, exponent)
    return None


def read_file_table(bhd):
    bucket_count, buckets_offset = struct.unpack_from("<ii", bhd, 16)
    table = {}
    for b in range(bucket_count):
        count, offset = struct.unpack_from("<ii", bhd, buckets_offset + 8 * b)
        for k in range(count):
            name_hash, padded, unpadded, file_offset, _sha_offset, aes_offset = (
                struct.unpack_from("<QiiqqQ", bhd, offset + 40 * k)
            )
            table[name_hash] = (padded, unpadded, file_offset, aes_offset)
    return table


def extract(bhd, bdt_path, entry):
    padded, unpadded, file_offset, aes_offset = entry
    with open(bdt_path, "rb") as f:
        f.seek(file_offset)
        data = bytearray(f.read(padded))
    if aes_offset:
        cipher = Aes128(bhd[aes_offset : aes_offset + 16])
        (range_count,) = struct.unpack_from("<i", bhd, aes_offset + 16)
        for r in range(range_count):
            start, end = struct.unpack_from("<qq", bhd, aes_offset + 20 + 16 * r)
            if start == -1 or end <= start:
                continue
            data[start:end] = cipher.decrypt(bytes(data[start:end]))
    return bytes(data[:unpadded]) if unpadded else bytes(data)


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument(
        "--game",
        required=True,
        help="Elden Ring Game folder (the one with eldenring.exe)",
    )
    parser.add_argument(
        "--uxm", required=True, help="Path to 'UXM Selective Unpack.exe'"
    )
    parser.add_argument(
        "--out", required=True, help="Folder to write extracted files into"
    )
    parser.add_argument("--from-file", help="Text file with one archive path per line")
    parser.add_argument(
        "paths", nargs="*", help="Archive paths such as /enus/vc800.bnk"
    )
    args = parser.parse_args()

    wanted = list(args.paths)
    if args.from_file:
        with open(args.from_file, encoding="utf-8") as f:
            wanted += [line.strip() for line in f if line.strip()]
    if not wanted:
        parser.error("no paths given")

    keys = load_rsa_keys(args.uxm)
    if not keys:
        sys.exit(f"No RSA public keys found in {args.uxm}")

    remaining = set(wanted)
    for archive in ARCHIVES:
        bhd_path = os.path.join(args.game, archive + ".bhd")
        if not os.path.exists(bhd_path):
            continue
        bhd = read_header(bhd_path, keys)
        if bhd is None:
            print(f"{archive}: none of UXM's keys opened this archive")
            continue
        table = read_file_table(bhd)
        print(f"{archive}: {len(table)} files")
        for path in sorted(remaining):
            entry = table.get(path_hash(path))
            if entry is None:
                continue
            data = extract(bhd, os.path.join(args.game, archive + ".bdt"), entry)
            dest = os.path.join(args.out, path.lstrip("/"))
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            with open(dest, "wb") as f:
                f.write(data)
            remaining.discard(path)

    print(f"extracted {len(wanted) - len(remaining)} of {len(wanted)}")
    for path in sorted(remaining):
        print(f"  not found: {path}")
    sys.exit(1 if remaining else 0)


if __name__ == "__main__":
    main()
