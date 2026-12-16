$Event(50, Default, function() {
    // test-only:begin
    $InitializeEvent(0, 1042363725);
    // test-only:end
});

// NPC800赤目商人カーレ_キャラ状態遷移 -- NPC800 Red-Eyed Merchant Kaare_Character state transition
$Event(4719, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    SetEventFlagID(4718, OFF);
    if (!AnyBatchEventFlags(4700, 4704)) {
        BatchSetNetworkconnectedEventFlags(4700, 4704, OFF);
        SetNetworkconnectedEventFlagID(4700, ON);
    }
    if (EventFlag(4701) && EventFlag(3000)) {
        BatchSetNetworkconnectedEventFlags(4700, 4704, OFF);
        SetNetworkconnectedEventFlagID(4700, ON);
    }
    if (!AnyBatchEventFlags(4705, 4719)) {
        BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
        SetNetworkconnectedEventFlagID(4705, ON);
    }
    if (EventFlag(4700)) {
        if (EventFlag(4717)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4705, ON);
        }
        if (EventFlag(4705) && EventFlag(1042369414)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4717, ON);
        }
        // He has said he is leaving the Church of Elleh: move him to Liurnia.
        if (EventFlag(4705) && EventFlag(1042369331)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4706, ON);
        }
        // test-only:begin
        // "Go back" in the test menu: return him to the Church of Elleh and
        // forget the departure and everything said in Liurnia.
        if (EventFlag(1042369332)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4705, ON);
            SetEventFlagID(1042369330, OFF);
            SetEventFlagID(1042369331, OFF);
            SetEventFlagID(1042369332, OFF);
            BatchSetEventFlags(1037429255, 1037429267, OFF);
        }
        // test-only:end
    }
L0:
    SetEventFlagID(1042369414, OFF);
    WaitFor(EventFlag(4718));
    RestartEvent();
});

// test-only:begin
// Test menu: hand the player the Burial Crow's Letter.
$Event(1042363725, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    WaitFor(EventFlag(1042369336));
    DirectlyGivePlayerItem(ItemType.Goods, 8156, 1042369336, 1);
    WaitFixedTimeFrames(1);
    SetEventFlagID(1042369336, OFF);
    RestartEvent();
});
// test-only:end
