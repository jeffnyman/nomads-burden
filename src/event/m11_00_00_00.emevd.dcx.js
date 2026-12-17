$Event(0, Default, function() {
    $InitializeEvent(0, 11003726);
});

// NPC800 Red-Eyed Merchant Kalé, arrives in Leyndell once he has said he is leaving Liurnia
$Event(11003726, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    EndIf(!EventFlag(4706));
    EndIf(!EventFlag(1037429263));
    SetEventFlagID(4718, ON);
});
