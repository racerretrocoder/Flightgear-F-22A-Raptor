# It makes sense to keep this seperate from the radar database, since it has nothing to do with radar.
var gunsimDatabase = {
    # hitBubbleSize - Test size in meters before doing hit calculation 
    # hitboxFile    - The file that contains the hitbox for that specific aircraft
    "F-22-Raptor": {"hitBubbleSize": 20, "hitboxFile": "Nasal/hitboxes/f22.hitbox", "numEngines": 2, "numTails": 2},
};