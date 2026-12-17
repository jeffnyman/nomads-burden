$Event(0, Default, function() {
    $InitializeEvent(0, 1037423721);
    $InitializeEvent(0, 1037423722);
    $InitializeEvent(0, 1037423720, 1037420710, 1037420711);
    $InitializeCommonEvent(0, 90005704, 1037420710, 4701, 4700, 1037429251, 3);
    $InitializeCommonEvent(0, 90005703, 1037420710, 4701, 4702, 1037429251, 4701, 4700, 4704, -1);
    $InitializeCommonEvent(0, 90005702, 1037420710, 4703, 4700, 4704);
    $InitializeCommonEvent(0, 90005704, 1037420711, 4701, 4700, 1037429252, 3);
    $InitializeCommonEvent(0, 90005703, 1037420711, 4701, 4702, 1037429252, 4701, 4700, 4704, 0);
    $InitializeCommonEvent(0, 90005728, 1037420711, 1037422715, 1037422716);
    $InitializeCommonEvent(0, 90005727, 4701, 1037420710, 1037420711, 4700, 4703);
});

$Event(50, Default, function() {
    SetCharacterBackreadState(1037420710, true);
    SetCharacterBackreadState(1037420711, true);
});

// NPC800 Red-Eyed Merchant Kalé, NPC initialization event, Liurnia
$Event(1037423720, Restart, function(chrEntityId, chrEntityId2) {
    DisableNetworkSync();
    WaitFixedTimeFrames(1);
    GotoIf(L5, EventFlag(4706));
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    DisableCharacter(chrEntityId2);
    SetCharacterBackreadState(chrEntityId2, true);
    WaitFor(EventFlag(4706));
    RestartEvent();
L5:
    GotoIf(L1, EventFlag(4700));
    GotoIf(L2, EventFlag(4701));
    GotoIf(L3, EventFlag(4702));
    GotoIf(L4, EventFlag(4703));
L1:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId2, false);
    EnableCharacter(chrEntityId2);
    SetCharacterTeamType(chrEntityId, TeamType.FriendlyNPC);
    SetCharacterTeamType(chrEntityId2, TeamType.FriendlyNPC);
    ForceAnimationPlayback(chrEntityId, 930003, false, false, false);
    GotoIf(L20, mainGroupAbuse);
L2:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId2, false);
    EnableCharacter(chrEntityId2);
    SetCharacterTeamType(chrEntityId, TeamType.HostileNPC);
    SetCharacterTeamType(chrEntityId2, TeamType.HostileNPC);
    Goto(L20);
L3:
    SetCharacterBackreadState(chrEntityId, false);
    EnableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId2, false);
    EnableCharacter(chrEntityId2);
    SetCharacterTeamType(chrEntityId, TeamType.HostileNPC);
    SetCharacterTeamType(chrEntityId2, TeamType.HostileNPC);
    Goto(L20);
L4:
    ForceCharacterTreasure(chrEntityId);
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    DisableCharacter(chrEntityId2);
    SetCharacterBackreadState(chrEntityId2, true);
    Goto(L20);
L20:
    WaitFor(!EventFlag(4706));
    RestartEvent();
});

// NPC800 Red-Eyed Merchant Kalé, arrives in Liurnia once he has said he is leaving Elleh
$Event(1037423721, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4705));
    EndIf(!EventFlag(1042369331));
    SetEventFlagID(4718, ON);
});

// NPC800 Red-Eyed Merchant Kalé, leaves Liurnia once he has said he is packing up
$Event(1037423722, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4706));
    EndIf(!EventFlag(1037429263));
    SetEventFlagID(4718, ON);
});
