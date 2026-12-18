def t800003500_x0():
    """State 0,1"""
    if GetEventFlag(4705):
        """State 3"""
        assert t800003500_x6()
    elif GetEventFlag(4708):
        """State 6"""
        assert t800003500_x9()
    elif GetEventFlag(4710):
        """State 7"""
        assert t800003500_x10()
    else:
        """State 2"""
        pass
    """State 8"""
    Label('L0')
    return 0
    """Unused"""
    """State 4"""
    assert t800003500_x7()
    Goto('L0')
    """State 5"""
    assert t800003500_x8()
    Goto('L0')

def t800003500_x5(val6=10, z5=12):
    """State 0"""
    while True:
        """State 4"""
        Label('L0')
        if GetEventFlag(4705):
            """State 2,9"""
            call = t800003500_x40()
            if call.Done():
                break
            elif not GetEventFlag(4705):
                pass
        elif GetEventFlag(4717):
            """State 5,6"""
            assert not GetEventFlag(4717)
        elif GetEventFlag(4709):
            """State 1,8"""
            call = t800003500_x39(val6=val6, z5=z5)
            if call.Done():
                break
            elif not GetEventFlag(4709):
                pass
        else:
            """State 3,7"""
            # actionbutton:6000:"Talk"
            call = t800003500_x46(actionbutton1=6000, flag5=6001, flag9=6000, flag10=6000, flag11=6000, flag12=6000,
                                  flag4=6000)
            if call.Done():
                break
            elif GetEventFlag(4705) or GetEventFlag(4709):
                pass
    """State 10"""
    Label('L1')
    return 0

def t800003500_x10():
    """State 0,3"""
    if not GetEventFlag(35000500):
        """State 4,6"""
        # talk:80007100:"The frenzied flame...burned me..."
        # talk:80007101:"I was not... a suitable home."
        # talk:80007102:"Unknown warrior..."
        # talk:80007103:"You, who reached the Three Fingers' abyss..."
        # talk:80007104:"Tell the one... Who will become Lord..."
        # talk:80007105:"Divest yourself of everything, and head to the door."
        # talk:80007106:"Divest yourself of everything..."
        # talk:80007107:"And pray to the Lord..."
        # talk:80007108:"To melt away the curses, suffering, and despair. And the Order, entire."
        # talk:80007109:"May chaos...take the world."
        # talk:80007110:"..."
        def WhilePaused():
            RequestAnimation(20041, -1)
        assert t800003500_x76(text2=80007100, mode4=1)
    else:
        """State 5,7"""
        # talk:80007200:"The frenzied flame...burned me..."
        # talk:80007201:"I was not... a suitable home."
        # talk:80007202:"Dear Lord, Lord of Chaos..."
        # talk:80007203:"Melt away the curses, suffering, and despair. And the Order, entire."
        # talk:80007204:"May chaos...take the world."
        # talk:80007205:"..."
        def WhilePaused():
            RequestAnimation(20041, -1)
        assert t800003500_x76(text2=80007200, mode4=1)
    """State 1"""
    SetEventFlag(35009270, FlagState.On)
    """State 2"""
    Quit()
    """Unused"""
    """State 8"""
    return 0

def t800003500_x39(val6=10, z5=12):
    """State 0"""
    while True:
        """State 3"""
        SetEventFlag(35002710, FlagState.Off)
        if GetEventFlag(4703):
            break
        elif not GetEventFlag(35002710) and GetDistanceToPlayer() < val6:
            """State 1"""
            SetEventFlag(35002710, FlagState.On)
            SetEventFlag(35009259, FlagState.On)
            """State 4"""
            # talk:80007000:"O Three Fingers, throw wide the door."
            # talk:80007001:"Please, bestow unto me the yellow flame of chaos."
            # talk:80007002:"A frenzied flame to melt away the curses, suffering, and despair. And the Order, entire."
            # talk:80007003:"May chaos take the world."
            # talk:80007004:"May chaos take the world."
            assert t800003500_x77(text1=80007000, mode3=1) and GetCurrentStateElapsedTime() > 35
    """State 2"""
    Quit()
    """Unused"""
    """State 5"""
    return 0
