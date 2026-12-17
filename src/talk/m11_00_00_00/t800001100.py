def t800001100_x37():
    """State 0,1"""
    if GetEventFlag(4705):
        """State 3"""
        assert t800001100_x43()
    elif GetEventFlag(4707):
        """State 5"""
        assert t800001100_x45()
    else:
        """State 2"""
        pass
    """State 8"""
    Label('L0')
    return 0
    """Unused"""
    """State 4"""
    assert t800001100_x44()
    Goto('L0')
    """State 6"""
    assert t800001100_x46()
    Goto('L0')
    """State 7"""
    assert t800001100_x47()
    Goto('L0')


def t800001100_x67():
    """State 0,13"""
    SetEventFlag(11009309, FlagState.Off)
    """State 1"""
    ClearPreviousMenuSelection()
    ClearTalkActionState()
    while True:
        """State 2"""
        ClearTalkListData()
        """State 18"""
        assert t800001100_x73()
        """State 3"""
        # action:20000010:"Purchase"
        AddTalkListData(1, 20000010, -1)
        # action:20000011:"Sell"
        AddTalkListData(2, 20000011, -1)
        # action:28000011:"About the cryptogram"
        AddTalkListDataIf(GetEventFlag(11009311), 3, 28000011, -1)
        # action:28000012:"About the letter"
        AddTalkListDataIf(GetEventFlag(11009312), 3, 28000012, -1)
        # goods:8181:Burial Crow's Letter
        # action:28000001:"Sell the Burial Crow's Letter"
        AddTalkListDataIf(ComparePlayerInventoryNumber(ItemType.Goods, 8181, CompareType.GreaterOrEqual, 1, False),
                          4, 28000001, -1)
        # test-only:begin
        # action:21020005:"Receive equipment of champions" (stand-in label: hands over the second letter)
        AddTalkListDataIf(not GetEventFlag(11007775), 7, 21020005, -1)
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
            call = t800001100_x54()
            assert not (CheckSpecificPersonMenuIsOpen(5, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        elif GetTalkListEntryResult() == 2:
            """State 7,12"""
            OpenSellShop(-1, -1)
            assert not (CheckSpecificPersonMenuIsOpen(6, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        elif GetTalkListEntryResult() == 3:
            """State 8,16"""
            assert t800001100_x70()
        elif GetTalkListEntryResult() == 4:
            """State 9,15"""
            assert t800001100_x68()
        # test-only:begin
        elif GetTalkListEntryResult() == 7:
            """State 22"""
            assert t800001100_x4(lot1=11000775)
        elif GetTalkListEntryResult() == 8:
            """State 21"""
            SetEventFlag(1042369332, FlagState.On)
            SetEventFlag(4718, FlagState.On)
        # test-only:end
        else:
            """State 10,17"""
            assert t800001100_x72()
            """State 19"""
            return 0


def t800001100_x68():
    """State 0,13"""
    call = t800001100_x0(action1=28001002)
    if call.Get() == 0:
        """State 2,1"""
        # goods:8181:Burial Crow's Letter
        PlayerEquipmentQuantityChange(ItemType.Goods, 8181, -1)
        """State 4"""
        ChangePlayerStat(PlayerStat.RunesCollected, ChangeType.Add, 2000)
        """State 5"""
        SetEventFlag(11009306, FlagState.On)
        """State 6"""
        SetEventFlag(11009309, FlagState.On)
        """State 14"""
        # talk:80005200:"Where...did you find this letter?"
        assert t800001100_x31(text2=80005200, mode4=1)
        """State 7"""
        ClearTalkListData()
        """State 8"""
        AddTalkListData(1, 28001003, -1)
        """State 9"""
        OpenConversationChoicesMenu(0)
        assert not (CheckSpecificPersonMenuIsOpen(12, 0) and not CheckSpecificPersonGenericDialogIsOpen(0))
        """State 10"""
        if GetTalkListEntryResult() == 1:
            """State 11,15"""
            assert t800001100_x69()
        else:
            """State 12"""
            pass
    elif call.Done():
        """State 3"""
        pass
    """State 16"""
    return 0
