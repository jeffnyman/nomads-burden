$Event(0, Default, function() {
    // test-only:begin
    // Nothing here can hurt you, so the walk to the test spots is safe.
    EnableCharacterInvincibility(10000);
    EnableCharacterImmortality(10000);
    $InitializeEvent(0, 35003717);
    // test-only:end
    $InitializeEvent(0, 35003713, 35009258, 11009307, 11009315);
    $InitializeEvent(0, 35003710, 35000710);
    $InitializeCommonEvent(0, 90005704, 35000710, 4701, 4700, 35009252, 3);
    $InitializeCommonEvent(0, 90005703, 35000710, 4701, 4702, 35009252, 4701, 4700, 4704, -1);
    $InitializeCommonEvent(0, 90005702, 35000710, 4703, 4700, 4704);
    $InitializeEvent(0, 35003714, 35002715);
    $InitializeEvent(0, 35003716);
    $InitializeEvent(0, 35003718);
    $InitializeEvent(0, 35003719);
    $InitializeEvent(0, 35003711, 35000711);
    $InitializeCommonEvent(0, 90005704, 35000711, 4701, 4700, 35009253, 3);
    $InitializeCommonEvent(0, 90005703, 35000711, 4701, 4702, 35009253, 4701, 4700, 4704, -1);
    $InitializeCommonEvent(0, 90005702, 35000711, 4703, 4700, 4704);
    $InitializeEvent(0, 35003712, 35000712);
    $InitializeCommonEvent(0, 90005702, 35000712, 4703, 4700, 4704);
    $InitializeEvent(0, 35003715, 35000712, 35009270);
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

// NPC800 Red-Eyed Merchant Kalé, NPC initialization event, praying to the Three Fingers
$Event(35003711, Restart, function(chrEntityId) {
    DisableNetworkSync();
    WaitFixedTimeFrames(1);
    GotoIf(L5, EventFlag(4709));
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    WaitFor(EventFlag(4709));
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
    ForceAnimationPlayback(chrEntityId, 930005, false, false, false);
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
    WaitFor(!EventFlag(4709));
    RestartEvent();
});

// NPC800 Red-Eyed Merchant Kalé, NPC initialization event, dies in the grip of the Three Fingers
$Event(35003712, Restart, function(chrEntityId) {
    DisableNetworkSync();
    WaitFixedTimeFrames(1);
    GotoIf(L5, EventFlag(4710));
    DisableCharacter(chrEntityId);
    SetCharacterBackreadState(chrEntityId, true);
    WaitFor(EventFlag(4710));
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
    ForceAnimationPlayback(chrEntityId, 930007, false, false, false);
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
    WaitFor(!EventFlag(4710));
    RestartEvent();
});

// NPC800 Red-Eyed Merchant Kalé, dies in the grip of the Three Fingers, transition on load
// You have been close enough to hear him pray: the next time this place
// loads, he has been through the door and come back burned.
$Event(35003716, Restart, function() {
    WaitFixedTimeFrames(1);
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4709));
    EndIf(!EventFlag(35009259));
    SetEventFlagID(35009260, ON);
    SetEventFlagID(4718, ON);
    EndEvent();
});

// NPC800 Red-Eyed Merchant Kalé, the capital has burned, transition on load
// The Leyndell he sat in is gone, or he packed up in Liurnia with nowhere
// left to go. Ask event 4719 to look again, so he is down here instead.
$Event(35003718, Restart, function() {
    WaitFixedTimeFrames(1);
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(118));
    EndIf(!(EventFlag(4706) || EventFlag(4707)));
    SetEventFlagID(4718, ON);
    EndEvent();
});

// NPC800 Red-Eyed Merchant Kalé, in front of the Three Fingers, transition on load
// He has said his piece by the grace. If you come back later instead of
// walking on to the door, he has gone ahead of you.
$Event(35003719, Restart, function() {
    WaitFixedTimeFrames(1);
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4708));
    EndIf(!(EventFlag(35009254) || EventFlag(35009255)));
    SetEventFlagID(35009261, ON);
    SetEventFlagID(4718, ON);
    EndEvent();
});

// test-only:begin
// One time only: forget what he has said in the reunion, so my test save can
// take the flame before he heads for the door and hear his reaction to it.
$Event(35003717, Default, function() {
    EndIf(EventFlag(1042369337));
    BatchSetEventFlags(35009254, 35009257, OFF);
    SetEventFlagID(1042369337, ON);
});
// test-only:end
