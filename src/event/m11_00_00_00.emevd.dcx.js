$Event(0, Default, function() {
    // test-only:begin
    // Nothing here can hurt you, so the walk to the test spots is safe.
    EnableCharacterInvincibility(10000);
    EnableCharacterImmortality(10000);
    // Put the pigeon back every time the capital loads, and start the
    // shortcut that carries you to it.
    SetEventFlagID(11007775, OFF);
    $InitializeEvent(0, 11003728);
    // test-only:end
    $InitializeEvent(0, 11003726);
    $InitializeEvent(0, 11003727, 11000381, 11007775, 11000775);
});

// NPC800 Red-Eyed Merchant Kalé, arrives in Leyndell once he has said he is leaving Liurnia
$Event(11003726, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4706));
    EndIf(!EventFlag(1037429263));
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

// test-only:begin
// Stand by the Lower Capital Church grace for a few seconds and you are
// carried to the pigeon, wherever it is standing.
$Event(11003728, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    WaitFor(InArea(10000, 11002798));
    WaitFixedTimeSeconds(3);
    WarpCharacterAndCopyFloor(10000, TargetEntityType.Area, 11002799, -1, 0);
});
// test-only:end
