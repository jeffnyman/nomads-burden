def t800003500_x0():
    """State 0,1"""
    if GetEventFlag(4705):
        """State 3"""
        assert t800003500_x6()
    elif GetEventFlag(4708):
        """State 6"""
        assert t800003500_x9()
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
    """State 7"""
    assert t800003500_x10()
    Goto('L0')
