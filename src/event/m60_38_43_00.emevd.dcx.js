$Event(0, Default, function() {
    $InitializeEvent(0, 1038432380, 1038430381, 1038437200, 1038430200);
});

// The burial crow Kalé is looking for. Killing it hands over the letter
// directly, so nothing is lost if the bird ends up off the bridge. Once
// the letter has been taken, the bird no longer appears.
$Event(1038432380, Restart, function(chrEntityId, eventFlagId, itemLotId) {
    EndIf(!PlayerIsInOwnWorld());
    if (EventFlag(eventFlagId)) {
        DisableCharacter(chrEntityId);
        DisableCharacterCollision(chrEntityId);
        EndEvent();
    }
    WaitFor(CharacterDead(chrEntityId));
    AwardItemLot(itemLotId);
});
