# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Constants
var gravity = 398601000000000;

# Load all hitboxes on startup
var everythingHitbox = {};

foreach (var aircraft; keys(gundb.gunsimDatabase)) {
    everythingHitbox[aircraft] = hitbox.loadHitbox(resolvepath(gundb.gunsimDatabase[aircraft].hitboxFile));
}

###################### INITALIZE SIMULATION ######################

var timeStep = 0.0; # Simulate as fast as possible - once every frame

var ftToM = func (ft){
    return ft * FT2M;
};

var mToFt = func (m){
    return m * M2FT;
};

var calcOffset = func (offsetx, offsety, offsetz, latRad, lonRad, heading, pitch, roll) {
    # Precompute for faster math:
    var slat = math.sin(latRad);
    var slon = math.sin(lonRad);
    var clat = math.cos(latRad);
    var clon = math.cos(lonRad);

    var spit = math.sin(pitch);
    var shed = math.sin(heading);
    var srol = math.sin(roll);
    var cpit = math.cos(pitch);
    var ched = math.cos(heading);
    var crol = math.cos(roll);

    var xn = -offsetx * (cpit * ched) + offsety * (srol * spit * ched - crol * shed) - offsetz * (crol * spit * ched + srol * shed);
    var xe = -offsetx * (cpit * shed) + offsety * (srol * spit * shed + crol * ched) - offsetz * (crol * spit * shed - srol * ched);
    var xu = -offsetx * (spit) - offsety * (srol * cpit) + offsetz * (crol * cpit);

    var offsetx1 = xu * clat * clon - xn * slat * clon - xe * slon;
    var offsetx2 = xu * clat * slon - xn * slat * slon + xe * clon;
    var offsetx3 = xu * slat + xn * clat;

    return [offsetx1, offsetx2, offsetx3];
};

var findVelComponents = func (pitch, heading, roll, gunPitch, speed, latRad, lonRad, planevn, planeve, planevu){
    # Precompute for faster math:
    var slat = math.sin(latRad);
    var slon = math.sin(lonRad);
    var clat = math.cos(latRad);
    var clon = math.cos(lonRad);

    var spit = math.sin(pitch);
    var shed = math.sin(heading);
    var cpit = math.cos(pitch);
    var ched = math.cos(heading);

    # Calculate components for up, north, and east. It is simpler if gunpitch is 0, because then we don't have to deal with roll
    if (gunPitch == 0){
        var vn = speed * cpit * ched;
        var ve = speed * cpit * shed;
        var vu = speed * spit;
    }
    else {
        var srol = math.sin(roll);
        var crol = math.cos(roll);

        var sgpit = math.sin(gunPitch);
        var cgpit = math.cos(gunPitch);

        var vn = speed * (cpit * cgpit * ched - sgpit * (crol * spit * ched + srol * shed));
        var ve = speed * (cpit * cgpit * shed - sgpit * (crol * spit * shed - srol * ched));
        var vu = speed * (spit * cgpit + crol * cpit * sgpit);
    }

    # Account for plane velocity
    vn += planevn;
    ve += planeve;
    vu += planevu;

    # Calculate earth-centered velocity components
    var v1 = vu * clat * clon - vn * slat * clon - ve * slon;
    var v2 = vu * clat * slon - vn * slat * slon + ve * clon;
    var v3 = vu * slat + vn * clat;

    return [v1, v2, v3];
};

var findHeadingPitch = func (v1, v2, v3, latRad, lonRad){
    # Precompute for faster math:
    var slat = math.sin(latRad);
    var slon = math.sin(lonRad);
    var clat = math.cos(latRad);
    var clon = math.cos(lonRad);

    var vn = -v1 * slat * clon - v2 * slat * slon + v3 * clat;
    var ve = -v1 * slon + v2 * clon;
    var vu = v1 * clat * clon + v2 * clat * slon + v3 * slat;

    var heading = math.atan2(ve, vn);
    
    var v = math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2)); # Total velocity
    var pitch = math.asin(vu / v);

    # Convert rad to deg
    heading = heading * R2D;
    pitch = pitch * R2D;

    return [heading, pitch];
};

var findTargetLocal = func (targetPitch, targetHeading, targetRoll, targetLat, targetLon, targetAlt, pointx1, pointx2, pointx3){
    # Precompute for faster math:
    var slat = math.sin(targetLat * D2R);
    var slon = math.sin(targetLon * D2R);
    var clat = math.cos(targetLat * D2R);
    var clon = math.cos(targetLon * D2R);

    var spit = math.sin(targetPitch * D2R);
    var shed = math.sin(targetHeading * D2R);
    var srol = math.sin(targetRoll * D2R);
    var cpit = math.cos(targetPitch * D2R);
    var ched = math.cos(targetHeading * D2R);
    var crol = math.cos(targetRoll * D2R);

    var targetPos = geo.Coord.new();
    targetPos.set_latlon(targetLat, targetLon, targetAlt);

    var targetx1 = targetPos.x();
    var targetx2 = targetPos.y();
    var targetx3 = targetPos.z();

    var diffx1 = pointx1 - targetx1;
    var diffx2 = pointx2 - targetx2;
    var diffx3 = pointx3 - targetx3;

    # Rotate into local coords
    var localxn = -diffx1 * slat * clon - diffx2 * slat * slon + diffx3 * clat;
    var localxe = -diffx1 * slon + diffx2 * clon;
    var localxu = diffx1 * clat * clon + diffx2 * clat * slon + diffx3 * slat;

    # Heading and pitch rotations for plane
    var x1h = localxn * ched + localxe * shed;
    var x2h = -localxn * shed + localxe * ched;
    var x3h = -localxu;

    var x1hp = x1h * cpit - x3h * spit;
    var x2hp = x2h;
    var x3hp = x1h * spit + x3h * cpit;

    # Using x y z now, because we have rotated with respect to the plane
    var xTarget = x1hp;
    var yTarget = x2hp * crol + x3hp * srol;
    var zTarget = -x2hp * srol + x3hp * crol;

    return [-xTarget, yTarget, -zTarget]; # zTarget should point up, not down. Oh, and x should point aft too, not forward
};

var stdAtmo = func (alt){
    var Tb = 0;
    var L = 0;
    var Pb = 0;
    var base = 0;

    if (ftToM(alt) <= 11000){
        Tb = 288.15;
        L = -0.0065;
        Pb = 101325;
        base = 0;
    }
    elsif (ftToM(alt) <= 20000){
        Tb = 216.65;
        L = 0.0;
        Pb = 22632.06;
        base = 11000;
    }
    elsif (ftToM(alt) <= 32000){
        Tb = 216.65;
        L = 0.0010;
        Pb = 5474.889;
        base = 20000;
    }
    elsif (ftToM(alt) <= 47000){
        Tb = 228.65;
        L = 0.0028;
        Pb = 868.0187;
        base = 32000;
    }
    elsif (ftToM(alt) <= 51000){
        Tb = 270.65;
        L = 0.0;
        Pb = 110.9063;
        base = 47000;
    }
    elsif (ftToM(alt) <= 71000){
        Tb = 270.65;
        L = -0.0028;
        Pb = 66.93887;
        base = 51000;
    }
    else {
        Tb = 214.65;
        L = -0.0020;
        Pb = 3.956420;
        base = 71000;
    }

    return [Tb, L, Pb, base];
};

var machDrag = func (mach){
    if (mach < 0.7) {
        return 0.0125 * mach;
    }
    elsif (mach >= 0.7 and mach < 1.2) {
        return 0.3742 * math.pow(mach, 2) - 0.252 * mach + 0.0021;
    }
    elsif (mach >= 1.2) {
        return 0.2965 * math.pow(mach, -1.1506);
    }
};

var dynamicPress = func (alt, v1, v2, v3){
    var ae = stdAtmo(alt);

    if (ae[1] != 0) {
        var pressure = ae[2] * math.pow(1 + ae[1] * (ftToM(alt) - ae[3]) / ae[0], -0.0341632 / ae[1]);
    }
    else {
        var pressure = ae[2] * math.exp(-0.0341632 * (ftToM(alt) - ae[3]) / ae[0]);
    }

    var density = pressure / (287.05 * (ae[0] + ae[1] * (ftToM(alt) - ae[3])));
    var q = (1/2) * density * math.pow(math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2)), 2);

    return q;
};

var drag = func (alt, v1, v2, v3, area, cd) {
    var vmag = math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2));

    var ae = stdAtmo(alt);
    var mach = vmag / math.sqrt(1.4 * 287.05 * (ae[0] + ae[1] * (ftToM(alt) - ae[3])));

    var drag_coef = cd + machDrag(mach);
    var drag_coef = cd + machDrag(mach);
    var q = dynamicPress(alt, v1, v2, v3);

    var negV1 = -1 * v1;
    var negV2 = -1 * v2;
    var negV3 = -1 * v3;

    var drag_mag = drag_coef * q * area;

    var vec_Direc1 = negV1 / vmag;
    var vec_Direc2 = negV2 / vmag;
    var vec_Direc3 = negV3 / vmag;

    var drag_vec1 = vec_Direc1 * drag_mag;
    var drag_vec2 = vec_Direc2 * drag_mag;
    var drag_vec3 = vec_Direc3 * drag_mag;

    return [drag_vec1, drag_vec2, drag_vec3];
};

var getMpPos = func() {
    var players = props.globals.getNode("/ai/models").getChildren("multiplayer");

    # Going to populate this with all the MP positions for visible MP players
    var posList = {};
    foreach (var player; players) {
        if (player.getValue("valid")) {
            posList[player.getIndex()] = [player.getValue("position/global-x"),
                                player.getValue("position/global-y"),
                                player.getValue("position/global-z"),
                                player.getValue("orientation/pitch-deg"),
                                player.getValue("orientation/true-heading-deg"),
                                player.getValue("orientation/roll-deg"),
                                player.getValue("position/latitude-deg"),
                                player.getValue("position/longitude-deg"),
                                player.getValue("position/altitude-ft"),
                                player.getValue("sim/model/path"),
                                player.getValue("callsign")];
        }
    }

    return posList;
};

var findMpDistance = func(pointx1, pointx2, pointx3, targetx1, targetx2, targetx3) {
    var diffx1 = targetx1 - pointx1;
    var diffx2 = targetx2 - pointx2;
    var diffx3 = targetx3 - pointx3;

    return math.sqrt(math.pow(diffx1, 2) + math.pow(diffx2, 2) + math.pow(diffx3, 2))
};

var findClosestMp = func(posList, pointx1, pointx2, pointx3) {
    var currClosest = nil;
    var closestMP = "";
    var closestMPcallsign = "";
    var mpid = nil;

    if (posList != nil and size(posList) != 0) {
        foreach (var MP; keys(posList)){
            var tempDist = findMpDistance(pointx1, pointx2, pointx3, posList[MP][0], posList[MP][1], posList[MP][2]);

            if (currClosest == nil or tempDist < currClosest) {
                currClosest = tempDist;
                closestMP = posList[MP][9]; # The path
                closestMPcallsign = posList[MP][10]; # The callsign
                mpid = MP # The id
            }
        }
    }

    return [closestMP, mpid, currClosest, closestMPcallsign];
};

###################### SIMULATE BULLETS ######################
# Computation for all bullets, once per frame
var bulletList = {};
var posList = {};
var posListPast = {};
var windVel = [0, 0, 0];
var hitModels = [];

var updateBullets = func {
    # Get the previous MP positions from the last frame
    if (size(posListPast) == 0) {
        posListPast = getMpPos();
    }
    else {
        posListPast = posList;
    }

    # Find multiplayer pilots online
    posList = getMpPos();

    if (size(bulletList) > 0) {

        # Get plane position
        var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg")];

        # Get wind velocity
        var windVelneu = [-ftToM(getprop("/environment/wind-from-north-fps")), -ftToM(getprop("/environment/wind-from-east-fps")), ftToM(getprop("/environment/wind-from-down-fps"))];

        # Convert wind velocity into ECEF coords
        windVel = findVelComponents(0, 0, 0, 0, 0, planePos[0] * D2R, planePos[1] * D2R, windVelneu[0], windVelneu[1], windVelneu[2]);

        # Update bullets
        foreach (var bulletUpdated; keys(bulletList)) {
            bulletList[bulletUpdated].bulletSim();
        }
    }

    # Remove hitmodels that are older than 3 seconds
    var currTime = getprop("/sim/time/elapsed-sec");

    while (size(hitModels) > 0 and currTime - hitModels[0][1] > 3) {
        hitModels[0][0].remove(); # Remove the 3D model
        hitModels = subvec(hitModels, 1); # Remove the vector entry for the hitmodel
    }
};

var bulletSimulation = maketimer(timeStep, updateBullets);
bulletSimulation.simulatedTime = 1;
bulletSimulation.start();

# Helper function to initialize a 3D model
var bullet3D = func(lat, lon, alt, heading, pitch, roll, path) {
    var n = props.globals.getNode("models", 1);

    for(var i = 0 ; 1 ; i += 1)
    {
        if(n.getChild("model", i, 0) == nil)
        {
            break;
        }
    }

    var m = n.getChild("model", i, 1);

    m.getNode("path", 1).setValue(path);
    m.getNode("latitude-deg", 1).setDoubleValue(lat);
    m.getNode("longitude-deg", 1).setDoubleValue(lon);
    m.getNode("elevation-ft", 1).setDoubleValue(alt);
    m.getNode("heading-deg", 1).setDoubleValue(heading);
    m.getNode("pitch-deg", 1).setDoubleValue(pitch);
    m.getNode("roll-deg", 1).setDoubleValue(roll);

    m.getNode("latitude-deg-prop", 1).setValue(m.getNode("latitude-deg").getPath());
    m.getNode("longitude-deg-prop", 1).setValue(m.getNode("longitude-deg").getPath());
    m.getNode("elevation-ft-prop", 1).setValue(m.getNode("elevation-ft").getPath());
    m.getNode("heading-deg-prop", 1).setValue(m.getNode("heading-deg").getPath());
    m.getNode("pitch-deg-prop", 1).setValue(m.getNode("pitch-deg").getPath());
    m.getNode("roll-deg-prop", 1).setValue(m.getNode("roll-deg").getPath());
    m.getNode("load", 1).remove();
    return m;
}

# This function will be called every time a bullet is fired, and simulates them over time
var bullet = {
    new: func (num, node){
        var bullet = { parents: [bullet] };

        # Get aircraft position/orientation, and calculate v components
        var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg"), getprop("/position/altitude-ft")]; # Latitude, Longitude, Altitude
        var planeOrientation = [getprop("/orientation/heading-deg"), getprop("/orientation/pitch-deg"), getprop("/orientation/roll-deg")]; # Heading deg, Pitch deg
        var planeComponents = [getprop("/velocities/speed-north-fps"), getprop("/velocities/speed-east-fps"), -getprop("/velocities/speed-down-fps")];

        # Init bullet stuf
        bullet.bulletNum = num;
        bullet.bulletPos = geo.Coord.new();
        bullet.bulletPos.set(geo.aircraft_position());

        # Apply offsets
        var offsets = calcOffset(node.getValue("offsetx"),
                                node.getValue("offsety"),
                                node.getValue("offsetz"),
                                bullet.bulletPos.lat() * D2R,
                                bullet.bulletPos.lon() * D2R,
                                planeOrientation[0] * D2R,
                                planeOrientation[1] * D2R,
                                planeOrientation[2] * D2R);

        bullet.bulletPos.set_xyz(bullet.bulletPos.x() + offsets[0], bullet.bulletPos.y() + offsets[1], bullet.bulletPos.z() + offsets[2]);

        # Get the type of ordinance
        bullet.typeOrd = node.getValue("name");

        # Init bullet aero
        var bulletSpeed = node.getValue("velocity");
        bullet.bulletMass = node.getValue("weight");
        bullet.bulletArea = node.getValue("area");
        bullet.bulletCd = node.getValue("cd");
        var gunPitch = node.getValue("gunpitch");

        # Apply position offsets
        var components = findVelComponents((planeOrientation[1]) * D2R,              # Plane pitch in radians
                                            planeOrientation[0] * D2R,               # Plane heading in radians
                                            planeOrientation[2] * D2R,               # Plane roll in radians
                                            gunPitch * D2R,                         # Gun pitch in radians
                                            bulletSpeed,                            # Muzzle velocity
                                            bullet.bulletPos.lat() * D2R,           # Latitude in radians
                                            bullet.bulletPos.lon() * D2R,           # Longitude in radians
                                            ftToM(planeComponents[0]),              # Plane velocity north component
                                            ftToM(planeComponents[1]),              # Plane velocity east component
                                            ftToM(planeComponents[2]));             # Plane velocity up component

        bullet.v1 = components[0];
        bullet.v2 = components[1];
        bullet.v3 = components[2];

        bullet.gndElev = getprop("/position/ground-elev-m");

        bullet.hit = [0, "", nil];

        # Time handling to make sure bullets are simulated in actual time, not maketimer time, in case error is accumulated between frames.
        bullet.bulletPastTime = getprop("/sim/time/elapsed-sec");
        bullet.bulletTimeDiff = 0;

        bullet.tracer = 0;

        # Show a model every 5 bullets
        var modelPath = node.getValue("modelpath");
        var tracerFrequency = node.getValue("tracerfreq");

        if (math.mod(bullet.bulletNum, tracerFrequency) == 0) {
            bullet.model = bullet3D(bullet.bulletPos.lat(),
                                    bullet.bulletPos.lon(),
                                    mToFt(bullet.bulletPos.alt()),
                                    planeOrientation[0],
                                    planeOrientation[1],
                                    planeOrientation[2],
                                    modelPath);
            bullet.tracer = 1;
        }
        else {
            bullet.model = nil;
        }

        # Define the model to be shown when there is a hit
        bullet.hitModelPath = node.getValue("hitpath");

        return bullet;
    },

    bulletSim: func {
        # Init
        var latRad = me.bulletPos.lat() * D2R;
        var lonRad = me.bulletPos.lon() * D2R;
        var alt = mToFt(me.bulletPos.alt()); # Altitude in feet
        var mass = me.bulletMass; # 0.1kg
        var currentTime = getprop("/sim/time/elapsed-sec");

        me.bulletTimeDiff = currentTime - me.bulletPastTime;

        var x1 = me.bulletPos.x();
        var x2 = me.bulletPos.y();
        var x3 = me.bulletPos.z();

        var magx = math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));

        # Find drag vector using the velocity of the wind and the bullet
        var drag = drag(alt, me.v1 - windVel[0], me.v2 - windVel[1], me.v3 - windVel[2], me.bulletArea, me.bulletCd);

        # Acceleration vectors
        var a1 = -1 * gravity * x1 / (math.pow(magx, 3)) + (drag[0] / mass);
        var a2 = -1 * gravity * x2 / (math.pow(magx, 3)) + (drag[1] / mass);
        var a3 = -1 * gravity * x3 / (math.pow(magx, 3)) + (drag[2] / mass);

        # Apply accelerations to velocity and position
        me.v1 += a1 * me.bulletTimeDiff;
        me.v2 += a2 * me.bulletTimeDiff;
        me.v3 += a3 * me.bulletTimeDiff;

        x1 += me.v1 * me.bulletTimeDiff;
        x2 += me.v2 * me.bulletTimeDiff;
        x3 += me.v3 * me.bulletTimeDiff;

        ###################### HIT CALCULATION ######################

        var closestMP = nil;

        var mpCheck = props.globals.getNode("/ai/models/multiplayer");
        if (mpCheck != nil) {
            # Line setup
            var pointx1new = x1;
            var pointx2new = x2;
            var pointx3new = x3;

            # These have not been updated yet, so we use them as the previous datapoint
            var pointx1prev = me.bulletPos.x();
            var pointx2prev = me.bulletPos.y();
            var pointx3prev = me.bulletPos.z();

            closestMP = findClosestMp(posList, pointx1prev, pointx2prev, pointx3prev);

            if (closestMP[1] != nil) {
                var mpNode = props.globals.getNode("ai/models/multiplayer[" ~ closestMP[1] ~ "]/sim/model/path");
                var modelName = damage.getModel(mpNode);

                # Check if the model name exists in the gunsim database for the
                # closest multiplayer pilot, and check if the bullet is within the
                # bubble defined in the database before doing precise hit calculation
                var gunsimCompatible = 0;

                if (contains(everythingHitbox, modelName)) {
                    gunsimCompatible = 1;
                }

                # Pad the hitbox bubble check size to deal with frame rate. Multiply by 2.5 to account for the target's movement.
                # Without getting MP velocity, this is the easiest way to implement this.
                var padSize = me.bulletTimeDiff * math.sqrt(math.pow(me.v1, 2) + math.pow(me.v2, 2) + math.pow(me.v3, 2)) * 2.5;

                if (gunsimCompatible and
                    contains(posListPast, closestMP[1]) and
                    contains(posList, closestMP[1]) and
                    closestMP[2] <= padSize + gundb.gunsimDatabase[modelName].hitBubbleSize) {
                    # Get previous position
                    var targetPitchPast = posListPast[closestMP[1]][3];         # The pitch of the plane closest to the bullet
                    var targetHeadingPast = posListPast[closestMP[1]][4];       # The heading of the plane closest to the bullet
                    var targetRollPast = posListPast[closestMP[1]][5];          # The roll of the plane closest to the bullet

                    var targetLatPast = posListPast[closestMP[1]][6];           # The lat of the plane closest to the bullet
                    var targetLonPast = posListPast[closestMP[1]][7];           # The lon of the plane closest to the bullet
                    var targetAltPast = ftToM(posListPast[closestMP[1]][8]);    # The alt in meters of the plane closest to the bullet
                    
                    # Get current position
                    var targetPitch = posList[closestMP[1]][3];         # The pitch of the plane closest to the bullet
                    var targetHeading = posList[closestMP[1]][4];       # The heading of the plane closest to the bullet
                    var targetRoll = posList[closestMP[1]][5];          # The roll of the plane closest to the bullet

                    var targetLat = posList[closestMP[1]][6];           # The lat of the plane closest to the bullet
                    var targetLon = posList[closestMP[1]][7];           # The lon of the plane closest to the bullet
                    var targetAlt = ftToM(posList[closestMP[1]][8]);    # The alt in meters of the plane closest to the bullet

                    # Move to target coords
                    var pointsLocalPrev = findTargetLocal(targetPitchPast,
                                                            targetHeadingPast,
                                                            targetRollPast,
                                                            targetLatPast,
                                                            targetLonPast,
                                                            targetAltPast,
                                                            pointx1prev,
                                                            pointx2prev,
                                                            pointx3prev);

                    var pointsLocalNew = findTargetLocal(targetPitch,
                                                            targetHeading,
                                                            targetRoll,
                                                            targetLat,
                                                            targetLon,
                                                            targetAlt,          # Altitude in meters
                                                            pointx1new,
                                                            pointx2new,
                                                            pointx3new);

                    # Find line
                    var vecx = pointsLocalNew[0] - pointsLocalPrev[0];
                    var vecy = pointsLocalNew[1] - pointsLocalPrev[1];
                    var vecz = pointsLocalNew[2] - pointsLocalPrev[2];

                    # Check for hits!
                    me.hit = hitbox.checkHit(vecx,
                                            vecy,
                                            vecz,
                                            pointsLocalPrev[0],
                                            pointsLocalPrev[1],
                                            pointsLocalPrev[2],
                                            everythingHitbox[modelName]
                                            );
                }
            }
        }

        ###################### SETUP FOR NEXT ITERATION ######################

        me.bulletPos.set_xyz(x1, x2, x3);

        var newLat = me.bulletPos.lat();
        var newLon = me.bulletPos.lon();
        var newAlt = mToFt(me.bulletPos.alt());

        if (me.tracer) {
            var bulletOrientation = findHeadingPitch(me.v1, me.v2, me.v3, newLat * D2R, newLon * D2R);
            me.updateModel(newLat, newLon, newAlt, bulletOrientation);
        }

        var debugging = 0;

        # MP props for debuging
        if (debugging == 1) {
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/lat", newLat);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/lon", newLon);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/alt", newAlt);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/x1", x1);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/x2", x2);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/x3", x3);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/heading", bulletOrientation[0]);
            setprop("/payload/armament/guns/debug/bullet[" ~ me.bulletNum ~ "]/pitch", bulletOrientation[1]);
        }

        me.bulletPastTime = currentTime;

        # Stop the simulation if needed
        if (me.gndElev == nil or me.bulletPos.alt() < me.gndElev+2){
            # Delete this bullet from the tracked list and remove the tracer model
            delete(bulletList, me.bulletNum);
            me.removeModel();
            
            # Show the hit model
            append(hitModels, [bullet3D(me.bulletPos.lat(), me.bulletPos.lon(), mToFt(me.bulletPos.alt()), 0, 0, 0, me.hitModelPath), currentTime]);
        }
        elsif (me.hit[0] == 1){
            # Delete this bullet from the tracked list and remove the tracer model
            delete(bulletList, me.bulletNum);
            me.removeModel();
            
            # Show the hit model
            append(hitModels, [bullet3D(me.bulletPos.lat(), me.bulletPos.lon(), mToFt(me.bulletPos.alt()), 0, 0, 0, me.hitModelPath), currentTime]);

            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/hit_hitbox", me.hit[1]);
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/hit_hitboxnum", me.hit[2]);
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/hit_callsign", closestMP[3]); # The callsign of the hit player
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/hit_time", currentTime); # When the hitbox was hit
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/hit_modelpath", closestMP[0]);
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]/typeord", me.typeOrd); # The type of shell

            # Put the bullets that hit things into properties
            setprop("/payload/armament/guns/impact/bullet[" ~ me.bulletNum ~ "]", me.hit[2]);

            # Set to the current time for the listner to pick up
            setprop("/payload/armament/guns/impact/hit_time", currentTime);
        }

        return me;
    },
    updateModel: func (lat, lon, alt, orientation) {
        if (me.model != nil) {
            me.model.getNode("latitude-deg").setValue(lat);
            me.model.getNode("longitude-deg").setValue(lon);
            me.model.getNode("elevation-ft").setValue(alt);
            me.model.getNode("heading-deg").setValue(orientation[0]);
            me.model.getNode("pitch-deg").setValue(orientation[1]);
            me.model.getNode("roll-deg").setValue(0);
        }
    },
    removeModel: func {
        if (me.model != nil) {
            me.model.remove();
        }
    }
};

# Bullet/gun setup
var bulletNum = 0;
var firingGuns = {};

var createBullet = func(gunNode) {
    bulletNum += 1;
    bulletList[bulletNum] = bullet.new(bulletNum, gunNode);
}

var fireBullets = func(delay, gunNode) {
    # Fire first shot
    createBullet(gunNode);

    # Start machine gunning
    firingGuns[gunNode.getPath()] = maketimer(delay, func { createBullet(gunNode) });
    firingGuns[gunNode.getPath()].simulatedTime = 1;
    firingGuns[gunNode.getPath()].start();
}

var guns = props.globals.getNode("payload/armament/guns").getChildren();

var getTrigger = func(trigger) {
    if (trigger.getValue() == 1) {
        print("FIRING FIRING FIRING!!!!!");
        foreach (var gun; guns) {
            # Check that the gun is the right gun and that it is not firing
            if (gun.getValue("trigger") == trigger.getPath() and !contains(firingGuns, gun.getPath())) {
                var bulletDelay = num(gun.getValue("delay"));

                fireBullets(bulletDelay, gun);
            }
        }
    }
    else {
        foreach (var gun; guns) {
            # Check that the gun is the right gun and that it is already firing
            if (gun.getValue("trigger") == trigger.getPath() and contains(firingGuns, gun.getPath())) {
                firingGuns[gun.getPath()].stop();
                delete(firingGuns, gun.getPath());
            }
        }
    }
}

if (guns != nil) {
    foreach (var gun; guns) {
        if (gun.getValue("trigger") != nil) {
            setlistener(gun.getValue("trigger"), getTrigger, 0, 0);
        }
    }
}
else {
    print("Guns not initalized");
}
