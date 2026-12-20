$Event(50, Default, function() {
    // test-only:begin
    // Unlock the Gate Town Bridge grace, the nearest one to the burial crow.
    SetEventFlagID(76222, ON);
    // Unlock the Avenue Balcony grace in Leyndell, the nearest one to Kalé,
    // and mark the Academy of Raya Lucaria as found, which his last Liurnia
    // topic waits for.
    SetEventFlagID(71104, ON);
    // Unlock the Lower Capital Church grace too: it is on the same level
    // as the well, so the pigeon is a walk away with no drop.
    SetEventFlagID(71103, ON);
    SetEventFlagID(62200, ON);
    // Unlock the Cathedral of the Forsaken grace under the capital, the
    // nearest one to where Kalé ends up, and count its boss as beaten so
    // the room is safe to warp into.
    SetEventFlagID(73500, ON);
    SetEventFlagID(35000800, ON);
    // Open Morgott's seal on the passage behind the cathedral altar.
    SetEventFlagID(35000504, ON);
    // Unlock the Frenzied Flame Proscription grace, the one beside him.
    SetEventFlagID(73504, ON);
    // test-only:end
});

// NPC800赤目商人カーレ_キャラ状態遷移 -- NPC800 Red-Eyed Merchant Kaare_Character state transition
$Event(4719, Restart, function() {
    EndIf(!PlayerIsInOwnWorld());
    SetEventFlagID(4718, OFF);
    // test-only:begin
    // One time only: bring him back if an earlier test build dropped him
    // down the shaft under the capital.
    if (EventFlag(4703) && !EventFlag(1042369336)) {
        BatchSetNetworkconnectedEventFlags(4700, 4704, OFF);
        SetNetworkconnectedEventFlagID(4700, ON);
    }
    SetEventFlagID(1042369336, ON);
    // test-only:end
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
        // He has said he is packing up in Liurnia: move him to Leyndell.
        if (EventFlag(4706) && EventFlag(1037429263)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4707, ON);
        }
        // He has talked about the well and you have gone down it: move him
        // under the capital.
        if (EventFlag(4707) && EventFlag(35009258)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4708, ON);
        }
        // The capital has burned, and the Leyndell he was in, or was about
        // to move to, is gone. He finds his own way under it.
        if (EventFlag(4707) && EventFlag(118)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4708, ON);
        }
        // You have heard him out and walked toward the Three Fingers: he
        // goes to the door to pray.
        if (EventFlag(4708) && EventFlag(35009261)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4709, ON);
        }
        // You have heard him pray and the place has loaded again: he has
        // been through the door, and it burned him.
        if (EventFlag(4709) && EventFlag(35009260)) {
            BatchSetNetworkconnectedEventFlags(4705, 4719, OFF);
            SetNetworkconnectedEventFlagID(4710, ON);
        }
        // Once he is under the capital, all three of his signs show.
        if (AnyBatchEventFlags(4708, 4710)) {
            SetEventFlagID(1042369335, ON);
            SetEventFlagID(1037429250, ON);
            SetEventFlagID(11009315, ON);
        }
        // Once he is in Leyndell, his sign shows in Liurnia. The message the
        // developers left in the capital stays hidden while he sits there:
        // it is the sign he leaves when he moves on.
        if (EventFlag(4707)) {
            SetEventFlagID(1042369335, ON);
            SetEventFlagID(1037429250, ON);
            SetEventFlagID(11009315, OFF);
        }
        // Once he is in Liurnia, his sign shows at the Church of Elleh.
        if (EventFlag(4706)) {
            SetEventFlagID(1042369335, ON);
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
            SetEventFlagID(1042369335, OFF);
            SetEventFlagID(1037429250, OFF);
            SetEventFlagID(11009315, OFF);
            BatchSetEventFlags(11009305, 11009312, OFF);
            SetEventFlagID(35009258, OFF);
            BatchSetEventFlags(35009254, 35009257, OFF);
            BatchSetEventFlags(35009259, 35009261, OFF);
            SetEventFlagID(35009250, OFF);
            SetEventFlagID(35009270, OFF);
            // Take the second letter and the gift's pickup flag back, and
            // put the pigeon back by the well.
            RemoveItemFromPlayer(ItemType.Goods, 8181, 1);
            SetEventFlagID(11007775, OFF);
            SetEventFlagID(11007776, OFF);
            // Take the letter back and put the burial crow back on its bridge.
            RemoveItemFromPlayer(ItemType.Goods, 8156, 1);
            SetEventFlagID(1038437200, OFF);
            BatchSetEventFlags(1037429255, 1037429267, OFF);
        }
        // test-only:end
    }
L0:
    SetEventFlagID(1042369414, OFF);
    WaitFor(EventFlag(4718));
    RestartEvent();
});
