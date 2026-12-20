$Event(0, Default, function() {
    // test-only:begin
    // Nothing here can hurt you, so the walk to the test spots is safe.
    EnableCharacterInvincibility(10000);
    EnableCharacterImmortality(10000);
    // Put the pigeon back every time the capital loads.
    SetEventFlagID(11007775, OFF);
    // test-only:end
    $InitializeEvent(0, 11003726);
    $InitializeEvent(0, 11003727, 11000381, 11007775, 11000775);
    $InitializeEvent(0, 11003728);
    $InitializeEvent(0, 11003729, 11000706);
    $InitializeCommonEvent(0, 90005704, 11000706, 4701, 4700, 11009316, 3);
    $InitializeCommonEvent(0, 90005703, 11000706, 4701, 4702, 11009316, 4701, 4700, 4704, 0);
    $InitializeCommonEvent(0, 90005728, 11000706, 11002716, 11002717);
    $InitializeCommonEvent(0, 90005727, 4701, 11000705, 11000706, 4700, 4703);
});

$Event(50, Default, function() {
    SetCharacterBackreadState(11000706, true);
});

// NPC800 Red-Eyed Merchant Kalé, arrives in Leyndell once he has said he is leaving Liurnia
$Event(11003726, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4706));
    EndIf(!EventFlag(1037429263));
    SetEventFlagID(4718, ON);
});

// NPC800 Red-Eyed Merchant Kalé, leaves Leyndell once he has said he is heading down the well
// The developers' own event for this (35003713) only runs under the capital.
// This makes the same request when Leyndell loads, so he isn't still sitting
// on the main road after a rest.
$Event(11003728, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4707));
    EndIf(!EventFlag(11009307));
    SetEventFlagID(35009258, ON);
    SetEventFlagID(11009315, ON);
    SetEventFlagID(4718, ON);
});

// The carrier pigeon by the well, with the second letter on its leg. Killing
// it hands over the letter. Once the letter has been taken, the bird no
// longer appears.
$Event(11003727, Restart, function(chrEntityId, eventFlagId, itemLotId) {
    EndIf(!PlayerIsInOwnWorld());
    if (EventFlag(eventFlagId)) {
        DisableCharacter(chrEntityId);
        DisableCharacterCollision(chrEntityId);
        EndEvent();
    }
    // Keep it from taking flight the moment you come near.
    DisableCharacterAI(chrEntityId);
    WaitFor(CharacterDead(chrEntityId));
    AwardItemLot(itemLotId);
});

// NPC800 Red-Eyed Merchant Kalé's mule, in Leyndell for as long as he is
$Event(11003729, Restart, function(chrEntityId) {
    DisableNetworkSync();
    WaitFixedTimeFrames(1);
    if (!EventFlag(4707) || EventFlag(4703)) {
        DisableCharacter(chrEntityId);
        SetCharacterBackreadState(chrEntityId, true);
        WaitFor(EventFlag(4707) && !EventFlag(4703));
        RestartEvent();
    }
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    if (EventFlag(4700)) {
        SetCharacterTeamType(chrEntityId, TeamType.FriendlyNPC);
    } else {
        SetCharacterTeamType(chrEntityId, TeamType.HostileNPC);
    }
    WaitFor(!EventFlag(4707) || EventFlag(4703));
    RestartEvent();
});
