$Event(0, Default, function() {
    // test-only:begin
    // Nothing here can hurt you, so the walk to the test spots is safe.
    EnableCharacterInvincibility(10000);
    EnableCharacterImmortality(10000);
    // test-only:end
    $InitializeEvent(0, 35003713, 35009258, 11009307, 11009315);
    $InitializeEvent(0, 35003710, 35000710);
    $InitializeCommonEvent(0, 90005704, 35000710, 4701, 4700, 35009252, 3);
    $InitializeCommonEvent(0, 90005703, 35000710, 4701, 4702, 35009252, 4701, 4700, 4704, -1);
    $InitializeCommonEvent(0, 90005702, 35000710, 4703, 4700, 4704);
});

// NPC800 Red-Eyed Merchant Kalé, NPC initialization event, reunion under the royal capital
$Event(35003710, Restart, function(chrEntityId) {
    DisableNetworkSync();
    WaitFixedTimeFrames(1);
    GotoIf(L5, EventFlag(4708));
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    WaitFor(EventFlag(4708));
    RestartEvent();
L5:
    GotoIf(L1, EventFlag(4700));
    GotoIf(L2, EventFlag(4701));
    GotoIf(L3, EventFlag(4702));
    GotoIf(L4, EventFlag(4703));
L1:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterTeamType(chrEntityId, TeamType.FriendlyNPC);
    ForceAnimationPlayback(chrEntityId, 930003, false, false, false);
    GotoIf(L20, mainGroupAbuse);
L2:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterTeamType(chrEntityId, TeamType.HostileNPC);
    Goto(L20);
L3:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterTeamType(chrEntityId, TeamType.HostileNPC);
    Goto(L20);
L4:
    ForceCharacterTreasure(chrEntityId);
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    Goto(L20);
L20:
    WaitFor(!EventFlag(4708));
    RestartEvent();
});
