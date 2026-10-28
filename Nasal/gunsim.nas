# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Gravity stuf
var timeStep = 0.05;

var gravity = 398601000000000;
var earthRadius = 6371000; # In m

var findVelComponents = func (pitch, heading, speed){
    # Convert deg to rad
    pitch = pitch;
    heading = heading;

    # Calculate components
    var v1 = speed * math.cos(pitch) * math.cos(heading);
    var v2 = speed * math.cos(pitch) * math.sin(heading);
    var v3 = speed * math.sin(pitch);

    return [v1, v2, v3];
};

var findHeadingPitch = func (vx, vy, vz){
    var heading = math.atan2(vy, vx);
    
    var v = math.sqrt(math.pow(vx, 2) + math.pow(vy, 2) + math.pow(vz, 2)); # Total velocity
    var pitch = math.asin(vz / v);

    # Convert rad to deg
    heading = heading * R2D;
    pitch = pitch * R2D;

    return [heading, pitch];
};

var findCartesianCoords = func (latRad, lonRad, alt){
    var x1 = (earthRadius + alt) * math.cos(latRad) * math.cos(lonRad);
    var x2 = (earthRadius + alt) * math.sin(latRad);
    var x3 = (earthRadius + alt) * math.cos(latRad) * math.sin(lonRad);

    return [x1, x2, x3];
};

var ftToM = func (ft) {
    return ft * 0.3048;
};

var mToFt = func (m) {
    return m * 3.28084;
}

var bulletSpeed = 1050; # Initial speed in m/s

# This function will be called every time a bullet is fired, and calculate the position of them over time
var bullet = {
    new: func (num){
        var bullet = { parents: [bullet] };

        # Get aircraft position/orentation
        var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg"), getprop("/position/altitude-ft")]; # Latitude, Longitude, Altitude
        var planeOrentation = [getprop("/orientation/heading-deg"), getprop("/orientation/pitch-deg")]; # Heading deg, Pitch deg

        bullet.bulletNum = num;
        bullet.bulletSpeed = bulletSpeed;
        bullet.bulletOrentation = planeOrentation;
        bullet.bulletPos = planePos;

        bullet.v1 = findVelComponents(planeOrentation[1] * D2R, planeOrentation[0] * D2R, bulletSpeed)[0];
        bullet.v2 = findVelComponents(planeOrentation[1] * D2R, planeOrentation[0] * D2R, bulletSpeed)[1];
        bullet.v3 = findVelComponents(planeOrentation[1] * D2R, planeOrentation[0] * D2R, bulletSpeed)[2];

        bullet.bulletSimulation = maketimer(timeStep, func { bullet.bulletSim(); });
        bullet.bulletSimulation.simulatedTime = 1;

        bullet.bulletSimulation.start();
    },

    bulletSim: func {
        # Init
        var latRad = me.bulletPos[0] * D2R;
        var lonRad = me.bulletPos[1] * D2R;
        var alt = ftToM(me.bulletPos[2]); # Altitude in meters
        var pitchRad = me.bulletOrentation[1] * D2R;
        var headingRad = me.bulletOrentation[0] * D2R;
        var speed = me.bulletSpeed;

        var x1 = findCartesianCoords(latRad, lonRad, alt)[0];
        var x2 = findCartesianCoords(latRad, lonRad, alt)[1];
        var x3 = findCartesianCoords(latRad, lonRad, alt)[2];

        # Acceleration vectors
        var a1 = -1 * gravity * x1 / (math.pow(math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2)), 3));
        var a2 = -1 * gravity * x2 / (math.pow(math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2)), 3));
        var a3 = -1 * gravity * x3 / (math.pow(math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2)), 3));

        # Apply accelerations to velocity and position
        me.v1 += a1 * timeStep;
        me.v2 += a2 * timeStep;
        me.v3 += a3 * timeStep;

        x1 += me.v1 * timeStep;
        x2 += me.v2 * timeStep;
        x3 += me.v3 * timeStep;

        # Normalize x
        var normx1 = x1 / math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));
        var normx2 = x2 / math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));
        var normx3 = x3 / math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));

        # Clamp floating point error
        if (normx1 > 1.0) { normx1 = 1.0; }
        else if (normx1 < -1.0) { normx1 = -1.0; }
        if (normx2 > 1.0) { normx2 = 1.0; }
        else if (normx2 < -1.0) { normx2 = -1.0; }
        if (normx3 > 1.0) { normx3 = 1.0; }
        else if (normx3 < -1.0) { normx3 = -1.0; }

        # Convert back into lat lon alt
        newLat = math.asin(normx2);
        newLon = math.atan2(normx3 / math.cos(newLat), normx1 / math.cos(newLat));

        newAlt = math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2)) - earthRadius;

        me.bulletPos = [newLat * R2D, newLon * R2D, mToFt(newAlt)];
        me.bulletOrentation = findHeadingPitch(me.v1, me.v2, me.v3);

        # Property stuffs
        var latprop = sprintf("/payload/armament/guns/bullet[%i]/lat", me.bulletNum);
        var lonprop = sprintf("/payload/armament/guns/bullet[%i]/lon", me.bulletNum);
        var altprop = sprintf("/payload/armament/guns/bullet[%i]/alt", me.bulletNum);
        var headingprop = sprintf("/payload/armament/guns/bullet[%i]/heading", me.bulletNum);
        var pitchprop = sprintf("/payload/armament/guns/bullet[%i]/pitch", me.bulletNum);

        setprop(latprop, me.bulletPos[0]);
        setprop(lonprop, me.bulletPos[1]);
        setprop(altprop, me.bulletPos[2]);
        setprop(headingprop, me.bulletOrentation[0]);
        setprop(pitchprop, me.bulletOrentation[1]);

        # Do the simulation
        if (me.bulletPos[2] <= 0){
            me.bulletSimulation.stop();
        }
    }
};

# The delay between firing each bullet
var bulletDelay = 0.01;

# Init the first bullet to be the 0th bullet xd
var bulletNum = 0;

var createBullet = func {
    bulletNum += 1;
    bullet.new(bulletNum);
};

var firing = maketimer(bulletDelay, createBullet);
firing.simulatedTime = 1;

var getTrigger = func {
    if (getprop("controls/armament/gun-trigger") == 1){
        print("FIRING FIRING FIRING!!!!!");
        firing.start();
    }

    if (getprop("controls/armament/gun-trigger") == 0){
        firing.stop();
    }
};

var getTriggerae = maketimer(0.0, getTrigger);
getTriggerae.start();
