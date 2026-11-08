# By Clash, KJ7NLL

# Get the hitbox path for the specific aircraft being checked
var hitboxPath = getprop("/payload/armament/hitboxPath");

# Modified for Phoenix's DTC loading code
var loadHitbox = func(hitboxPath) {
    print("loading hitbox for %s", hitboxPath.getValue());

    var data = nil;

    # Error and read file
    call(func{data=io.readfile(hitboxPath.getValue());},nil,var erroronload = []);
    if (size(erroronload)) {
        screen.log.write("Error loading hitbox file");
        screen.log.write(erroronload[0]);
    }
    # Do the parsing
    elsif (data != nil) {
        var datasplit = split("\n", data);

        var entries = size(datasplit);

        # Init for hitboxes
        var currentHitboxNum = -1; # The NEWHITBOX block will make it 0 if a face is read
        var currentHitboxName = "";

        var currentHitboxFace = 0;

        var hitbox = {};

        for(var i = 0; i < entries; i += 1) {
            var newVector = split(":", datasplit[i]); 
            
            # Syntax parser
            if (newVector[0] == "NEWHITBOX") {
                currentHitboxName = split(":", datasplit[i+1])[0];
                print(currentHitboxName);

                currentHitboxNum += 1;
                currentHitboxFace = -1; # The NEWFACE block will make it 0 if a face is read

                hitbox[currentHitboxNum] = {};
            }
            elsif (newVector[0] == "NEWFACE") {
                currentHitboxFace += 1;

                var faceNormal = [0,0,0];
                var faceOffset = 0;

                # Read the data
                faceNormal[0] = num(split(":", datasplit[i+1])[0]); # X
                faceNormal[1] = num(split(":", datasplit[i+2])[0]); # Y
                faceNormal[2] = num(split(":", datasplit[i+3])[0]); # Z

                faceOffset = num(split(":", datasplit[i+4])[0]); # Distance along normal

                hitbox[currentHitboxNum][currentHitboxFace] = [faceNormal, faceOffset, currentHitboxName];

                # Increment i since we are moving 4 lines down
                i += 4;
            }
        }
    }

    return [hitbox, currentHitboxNum];
}

# Note that the point positions are based on distances from aircraft origin in
# the ac file, not earth centered
var checkHit = func(pointx, pointy, pointz){
    var everythingHitbox = loadHitbox(hitboxPath);

    var hitboxes = everythingHitbox[0];
    var totalHitboxes = everythingHitbox[1];

    var currentCheck = [0, "", nil];

    for (var i = 0; i <= totalHitboxes; i++) {
        foreach(var face; keys(hitboxes[i])) {
            var normal = hitboxes[i][face][0];

            var normalx = normal[0];
            var normaly = normal[1];
            var normalz = normal[2];

            var offset = hitboxes[i][face][1];

            # If it fails on even one face, stop and go to the next hitbox
            if (normalx * pointx + normaly * pointy + normalz * pointz + offset >= 0) {
                currentCheck = [0, "", nil]; # The hit must have missed this face, so it must have missed this whole hitbox!
                break;
            }
            else {
                currentCheck = [1, hitboxes[i][face][2], i]; # We're good on this face!
            }
        }

        if (currentCheck[0] == 1) {
            break; # WE FOUND A HIT !!!!1
        }
    }

    if (currentCheck[0] == 1) {
        print("HIT!");
        print("Hit was on %s at position %f, %f, %f", );

        return currentCheck;
    }
    else {
        return currentCheck;
    }
};
