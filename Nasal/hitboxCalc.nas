# By Clash, KJ7NLL

# Modified from Phoenix's DTC loading code from the F-22
var loadHitbox = func(hitboxPath) {
    var data = nil;

    print(hitboxPath);

    # Error and read file
    call(func{data=io.readfile(hitboxPath);},nil,var erroronload = []);
    if (size(erroronload)) {
        print("Error loading hitbox file");
        print(erroronload[0]);
        print("ae");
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

                print(currentHitboxName);

                # Increment i since we are moving 4 lines down
                i += 4;
            }
        }
    }

    return [hitbox, currentHitboxNum];
};

var dotProduct = func(a1, a2, a3, b1, b2, b3){
    return a1 * b1 + a2 * b2 + a3 * b3;
};

# Note that the point positions are based on distances from aircraft origin in
# the ac file, not earth centered
var checkHit = func(vecx, vecy, vecz, pointx1, pointx2, pointx3, everythingHitbox){
    var hitboxes = everythingHitbox[0];
    var totalHitboxes = everythingHitbox[1];

    var hitList = [];
    var currentCheck = [0, "", nil];

    for (var i = 0; i <= totalHitboxes; i += 1) {
        # Line setup
        var tEnter = 0;
        var tExit = 1;

        var hit = true;

        # Cyrus-Beck Algorithm
        if (size(hitboxes[i]) > 0) {
            foreach(var face; keys(hitboxes[i])) {
                # Face setup
                var normal = hitboxes[i][face][0];

                var normalx = normal[0];
                var normaly = normal[1];
                var normalz = normal[2];

                var offset = hitboxes[i][face][1];

                # More line setup
                var normalDotLine = dotProduct(normalx, normaly, normalz, vecx, vecy, vecz);
                var normalDotPos = dotProduct(normalx, normaly, normalz, pointx1, pointx2, pointx3);

                # Handle div/0 errors in t
                if (normalDotLine == 0) {
                    if (normalDotPos > offset) {
                        hit = false;
                        break; # This happened outside the face, so not hit for this hitbox
                    }

                    continue;
                }

                var t = (offset - normalDotPos) / normalDotLine;

                # Line intercept calculation
                if (normalDotLine < 0) {
                    tEnter = math.max(tEnter, t);
                }
                else {
                    tExit = math.min(tExit, t);
                }

                if (tEnter > tExit) {
                    break; # The line missed this hitbox
                }
            }

            if (hit == false or tEnter > tExit) {
                currentCheck = [0, "", nil]; 
                continue; # There is not hit for this hitbox
            }
            else {
                currentCheck = [1, hitboxes[i][0][2], i]; # There is a HIT on this HITBOX!!!

                print("Adding possible hit to list");
                append(hitList, [currentCheck, tEnter]);
                
                # The bullet hit from 0 distance, so we know this was the closest hitbox
                if (tEnter == 0) {
                    break;
                }
            }
        }
    }

    # Find the first hitbox that was hit
    var tEnterMin = 1;
    var tEnterMinHitbox = nil;

    if (size(hitList) > 0) {
        foreach (var hitbox; hitList) {
            if (hitbox[1] <= tEnterMin) {
                tEnterMinHitbox = hitbox[0];
                tEnterMin = hitbox[1];
            }
        }
    }
    else {
        tEnterMinHitbox = currentCheck;
    }

    if (tEnterMinHitbox[0] == 1) {
        print("HIT!");
        print("HIT on ", tEnterMinHitbox[1]);
    }

    return tEnterMinHitbox;
};
