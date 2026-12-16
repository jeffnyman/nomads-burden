def t800006000_x37():
    """State 0,1"""
    if GetEventFlag(4705):
        """State 3"""
        assert t800006000_x43()
    elif GetEventFlag(4706):
        """State 4"""
        assert t800006000_x44()
    else:
        """State 2"""
        pass
    """State 8"""
    Label('L0')
    return 0
    """Unused"""
    """State 5"""
    assert t800006000_x45()
    Goto('L0')
    """State 6"""
    assert t800006000_x46()
    Goto('L0')
    """State 7"""
    assert t800006000_x47()
    Goto('L0')

def t800006000_x51():
    """State 0,19"""
    SetEventFlag(1042369306, FlagState.Off)
    """State 20"""
    SetEventFlag(1042369307, FlagState.Off)
    """State 1"""
    ClearPreviousMenuSelection()
    ClearTalkActionState()
    while True:
        """State 2"""
        ClearTalkListData()
        """State 27"""
        assert t800006000_x56()
        """State 29"""
        assert t800006000_x80()
        """State 3"""
        # action:20000010:"Purchase"
        AddTalkListData(1, 20000010, -1)
        # action:20000011:"Sell"
        AddTalkListData(2, 20000011, -1)
        # action:28000002:"About Kalé"
        AddTalkListDataIf(GetEventFlag(1042369319), 3, 28000002, -1)
        # action:28000004:"Talk"
        AddTalkListDataIf(GetEventFlag(1042369321), 3, 28000004, -1)
        # action:28000005:"Talk"
        AddTalkListDataIf(GetEventFlag(1042369322), 3, 28000005, -1)
        # action:28000004:"Talk"
        AddTalkListDataIf(GetEventFlag(1042369333), 3, 28000004, -1)
        # action:28000005:"Talk"
        AddTalkListDataIf(GetEventFlag(1042369334), 3, 28000005, -1)
        # action:28000014:"About the howling in Mistwood"
        AddTalkListDataIf(GetEventFlag(1042369320), 4, 28000014, -1)
        # action:28000015:"About Blaidd"
        AddTalkListDataIf(GetEventFlag(1042369325), 4, 28000015, -1)
        # goods:8500:Crafting Kit
        # action:28000003:"Recommendation"
        AddTalkListDataIf(ComparePlayerInventoryNumber(ItemType.Goods, 8500, CompareType.NotEqual, 1, False), 5,
                          28000003, -1)
        # action:20000009:"Leave"
        AddTalkListData(9, 20000009, -1)
        """State 4"""
        ShowShopMessage(TalkOptionsType.Regular)
        assert not (CheckSpecificPersonMenuIsOpen(1, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        """State 5"""
        if GetTalkListEntryResult() == 1:
            """State 6"""
            # goods:8500:Crafting Kit
            if ComparePlayerInventoryNumber(ItemType.Goods, 8500, CompareType.GreaterOrEqual, 1, False):
                """State 13"""
                pass
            else:
                """State 14,12"""
                SetEventFlag(1042369306, FlagState.On)
            """State 10"""
            OpenRegularShop(100500, 100524)
            RecordPlayLog(5)
            """State 24"""
            call = t800006000_x54()
            assert not (CheckSpecificPersonMenuIsOpen(5, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
            """State 18"""
            # goods:8500:Crafting Kit
            if ComparePlayerInventoryNumber(ItemType.Goods, 8500, CompareType.GreaterOrEqual, 1, False):
                """State 15,17"""
                SetEventFlag(1042369307, FlagState.On)
            else:
                """State 16"""
                pass
        elif GetTalkListEntryResult() == 2:
            """State 7,11"""
            OpenSellShop(-1, -1)
            assert not (CheckSpecificPersonMenuIsOpen(6, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        elif GetTalkListEntryResult() == 3:
            """State 8,25"""
            assert t800006000_x55()
        elif GetTalkListEntryResult() == 4:
            """State 23,30"""
            assert t800006000_x81()
        elif GetTalkListEntryResult() == 5:
            """State 21,28"""
            # talk:80000800:"You know, if you can spare the runes,"
            # talk:80000801:"you should buy yourself a crafting kit."
            # talk:80000802:"A crafting kit allows you to make basic items on your own."
            # talk:80000803:"Essential really, if you intend to survive out here for any duration."
            # talk:80000804:"The kit costs a bundle, and I admit, I do take my cut."
            # talk:80000805:"But the important thing is that you survive. Every customer counts, after all."
            assert t800006000_x31(text2=80000800, mode4=1)
            """State 22"""
            SetEventFlag(1042369314, FlagState.On)
        else:
            """State 9,26"""
            assert t800006000_x57()
            """State 31"""
            return 0

def t800006000_x55():
    """State 0,1"""
    if GetEventFlag(1042369319):
        """State 2,9"""
        # talk:80000700:"I am of a nomadic people."
        # talk:80000701:"Selling wares as I travel."
        # talk:80000702:"The land has been tainted by madness since the shattering of the Elden Ring."
        # talk:80000703:"It's only Tarnished like yourself who keep things from drying up entirely."
        # talk:80000704:"Let's say you're a very welcome customer."
        assert t800006000_x31(text2=80000700, mode4=1)
        """State 5"""
        SetEventFlag(1042369313, FlagState.On)
        """State 6"""
        SetEventFlag(1042362714, FlagState.On)
    elif GetEventFlag(1042369321):
        """State 3,10"""
        # talk:80001000:"There are others of my people who yet survive in these lands."
        # talk:80001001:"If the mood takes you when you meet one, then offer them some trade, won't you?"
        # talk:80001002:"My people, wanderers all, have long been spurned by the grace of gold."
        # talk:80001003:"Which is why we cannot settle, but instead are forced into this pitiful, unceasing journey."
        # talk:80001004:"But thanks to that, things are not so different for us now, though the Elden Ring is shattered."
        # talk:80001005:"I think this makes us kindred spirits of sorts."
        # talk:80001006:"Your people, the Tarnished, and mine."
        assert t800006000_x31(text2=80001000, mode4=1)
        """State 7"""
        SetEventFlag(1042369315, FlagState.On)
    elif GetEventFlag(1042369333):
        """State 13,14"""
        # talk:80001300:"Ah, by the way..."
        # talk:80001301:"Have you heard of the Great Caravan?"
        assert t800006000_x31(text2=80001300, mode4=1)
        """State 15"""
        # talk:80001400:"...I see, more's the pity."
        # talk:80001401:"Well, even we had a place to call home, once."
        # talk:80001402:"The Great Caravan, they called it... but it's been lost to us for ages."
        # talk:80001403:"I've been searching for it as long as I can remember."
        # talk:80001404:"And with a name like that,"
        # talk:80001405:"You'd hope they kept some fine goods there, eh."
        assert t800006000_x31(text2=80001400, mode4=1)
        """State 16"""
        SetEventFlag(1042369330, FlagState.On)
    elif GetEventFlag(1042369334):
        """State 17"""
        if not GetEventFlag(60830):
            """State 18,19"""
            # talk:80001600:"Oh, by the way. There's someone you should meet."
            # talk:80001601:"If you happen to hear a wolf's howl, make this signal under the source."
            assert t800006000_x31(text2=80001600, mode4=1)
            """State 20"""
            SetEventFlag(60830, FlagState.On)
            """State 21"""
            # gesture:73:Finger Snap
            AcquireGesture(73)
            assert GetCurrentStateElapsedTime() > 1
        else:
            """State 22"""
            pass
        """State 23"""
        # talk:80001100:"I suppose I shouldn't keep this from you."
        # talk:80001101:"I'm thinking of moving elsewhere for a time."
        # talk:80001102:"My people are wanderers all, which I won't deny is one reason..."
        # talk:80001103:"But I've done all I can here, in search of the Great Caravan."
        assert t800006000_x31(text2=80001100, mode4=1)
        """State 24"""
        SetEventFlag(1042369331, FlagState.On)
    else:
        """State 4,11"""
        # talk:80001200:"Perhaps you don't need to hear this, but..."
        # talk:80001201:"See that no harm comes to my kin."
        # talk:80001202:"We have a saying, we wanderers."
        # talk:80001203:"Lament not your solitude. Expect no sympathy. No regard. Nothing."
        # talk:80001204:"But if anyone dares harm us, show them no mercy."
        # talk:80001205:"That is our code, so to speak."
        # talk:80001206:"Just the way we are. Deeply... unforgiving."
        assert t800006000_x31(text2=80001200, mode4=1)
        """State 8"""
        SetEventFlag(1042369317, FlagState.On)
    """State 12"""
    return 0

def t800006000_x56():
    """State 0,1"""
    SetEventFlag(1042369319, FlagState.Off)
    SetEventFlag(1042369321, FlagState.Off)
    SetEventFlag(1042369322, FlagState.Off)
    SetEventFlag(1042369333, FlagState.Off)
    SetEventFlag(1042369334, FlagState.Off)
    """State 2"""
    if not GetEventFlag(1042369313):
        """State 3"""
        SetEventFlag(1042369319, FlagState.On)
    elif GetEventFlag(1042369313) and not GetEventFlag(1042362714) and not GetEventFlag(1042369315):
        """State 4"""
        SetEventFlag(1042369321, FlagState.On)
    elif GetEventFlag(1042369315) and not GetEventFlag(1042369317):
        """State 5"""
        SetEventFlag(1042369322, FlagState.On)
    elif GetEventFlag(1042369317) and not GetEventFlag(1042369330):
        """State 8"""
        SetEventFlag(1042369333, FlagState.On)
    elif (GetEventFlag(1042369330) and not GetEventFlag(1042369331) and (GetEventFlag(76200) or GetEventFlag(76201)
          or GetEventFlag(76202) or GetEventFlag(76203) or GetEventFlag(76244))):
        """State 9"""
        SetEventFlag(1042369334, FlagState.On)
    else:
        """State 6"""
        pass
    """State 7"""
    return 0

def t800006000_x60():
    """State 0,13"""
    SetEventFlag(1037429258, FlagState.Off)
    """State 1"""
    ClearPreviousMenuSelection()
    ClearTalkActionState()
    while True:
        """State 2"""
        ClearTalkListData()
        """State 18"""
        assert t800006000_x64()
        """State 3"""
        # action:20000010:"Purchase"
        AddTalkListData(1, 20000010, -1)
        # action:20000011:"Sell"
        AddTalkListData(2, 20000011, -1)
        # action:28000013:"About the burial crow"
        AddTalkListDataIf(GetEventFlag(1037429264), 3, 28000013, -1)
        # action:28000008:"About the letter"
        AddTalkListDataIf(GetEventFlag(1037429265), 3, 28000008, -1)
        # action:28000009:"About Kalé"
        AddTalkListDataIf(GetEventFlag(1037429266), 3, 28000009, -1)
        # action:28000010:"About the cryptogram"
        AddTalkListDataIf(GetEventFlag(1037429267), 3, 28000010, -1)
        # goods:8156:Burial Crow's Letter
        # action:28000000:"Sell the Burial Crow's Letter"
        AddTalkListDataIf(ComparePlayerInventoryNumber(ItemType.Goods, 8156, CompareType.GreaterOrEqual, 1, False),
                          4, 28000000, -1)
        # test-only:begin
        # action:21020005:"Receive equipment of champions"
        AddTalkListDataIf(not GetEventFlag(1037429256), 7, 21020005, -1)
        # action:26000004:"Go back"
        AddTalkListData(8, 26000004, -1)
        # test-only:end
        # action:20000009:"Leave"
        AddTalkListData(9, 20000009, -1)
        """State 4"""
        ShowShopMessage(TalkOptionsType.Regular)
        assert not (CheckSpecificPersonMenuIsOpen(1, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        """State 5"""
        if GetTalkListEntryResult() == 1:
            """State 6,11"""
            OpenRegularShop(100500, 100524)
            """State 14"""
            call = t800006000_x54()
            assert not (CheckSpecificPersonMenuIsOpen(5, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        elif GetTalkListEntryResult() == 2:
            """State 7,12"""
            OpenSellShop(-1, -1)
            assert not (CheckSpecificPersonMenuIsOpen(6, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        elif GetTalkListEntryResult() == 3:
            """State 8,15"""
            assert t800006000_x61()
        elif GetTalkListEntryResult() == 4:
            """State 9,16"""
            assert t800006000_x62()
        # test-only:begin
        elif GetTalkListEntryResult() == 7:
            """State 20"""
            SetEventFlag(1042369336, FlagState.On)
        elif GetTalkListEntryResult() == 8:
            """State 21"""
            SetEventFlag(1042369332, FlagState.On)
            SetEventFlag(4718, FlagState.On)
        # test-only:end
        else:
            """State 10,17"""
            assert t800006000_x71()
            """State 19"""
            return 0

def t800006000_x62():
    """State 0,8"""
    call = t800006000_x0(action1=28001001)
    if call.Get() == 0:
        """State 2,1"""
        # goods:8156:Burial Crow's Letter
        PlayerEquipmentQuantityChange(ItemType.Goods, 8156, -1)
        """State 4"""
        ChangePlayerStat(PlayerStat.RunesCollected, ChangeType.Add, 2000)
        """State 5"""
        SetEventFlag(1037429256, FlagState.On)
        """State 7"""
        SetEventFlag(1037422710, FlagState.On)
        """State 6"""
        SetEventFlag(1037429258, FlagState.On)
        """State 9"""
        # talk:80003300:"My thanks. I've been wanting to get my hands on this."
        assert t800006000_x31(text2=80003300, mode4=1)
    elif call.Done():
        """State 3"""
        pass
    """State 10"""
    return 0

def t800006000_x64():
    """State 0,2"""
    SetEventFlag(1037429264, FlagState.Off)
    SetEventFlag(1037429265, FlagState.Off)
    SetEventFlag(1037429266, FlagState.Off)
    SetEventFlag(1037429267, FlagState.Off)
    """State 1"""
    # goods:8156:Burial Crow's Letter
    if ComparePlayerInventoryNumber(ItemType.Goods, 8156, CompareType.NotEqual, 1, False) and not GetEventFlag(1037429256):
        """State 3"""
        SetEventFlag(1037429264, FlagState.On)
    elif not GetEventFlag(1037422710) and GetEventFlag(1037429256) and not GetEventFlag(1037429261):
        """State 4"""
        SetEventFlag(1037429265, FlagState.On)
    elif GetEventFlag(1037429261) and not GetEventFlag(1037429262):
        """State 5"""
        SetEventFlag(1037429266, FlagState.On)
    elif GetEventFlag(1037429262) and GetEventFlag(62200):
        """State 6"""
        SetEventFlag(1037429267, FlagState.On)
    else:
        """State 7"""
        pass
    """State 8"""
    return 0
