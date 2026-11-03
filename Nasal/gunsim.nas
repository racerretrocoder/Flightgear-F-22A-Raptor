# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Gravity stuf
var timeStep = 0.03;

var gravity = 398601000000000;
var earthRadius = 6371000; # In m

# Bullet setup
var bulletSpeed = 1050; # Bullet muzzle speed in m/s
var gunPitch = 2; # Note that there are less calculations if gunPitch is == 0, since we don't care about roll

var ftToM = func (ft){
    return ft * FT2M;
};

var mToFt = func (m){
    return m * M2FT;
};

var findVelComponents = func (pitch, heading, roll, gunPitch, speed, latRad, lonRad, planevn, planeve, planevu){
    # Calculate components for up, north, and east. It is simpler if gunpitch is 0, because then we don't have to deal with roll
    if (gunPitch == 0){
        var vn = speed * math.cos(pitch) * math.cos(heading);
        var ve = speed * math.cos(pitch) * math.sin(heading);
        var vu = speed * math.sin(pitch);
    }
    else {
        var vn = speed * (math.cos(pitch) * math.cos(gunPitch) * math.cos(heading) - math.sin(gunPitch) * (math.cos(roll) * math.sin(pitch) * math.cos(heading) + math.sin(roll) * math.sin(heading)));
        var ve = speed * (math.cos(pitch) * math.cos(gunPitch) * math.sin(heading) - math.sin(gunPitch) * (math.cos(roll) * math.sin(pitch) * math.sin(heading) - math.sin(roll) * math.cos(heading)));
        var vu = speed * (math.sin(pitch) * math.cos(gunPitch) + math.cos(roll) * math.cos(pitch) * math.sin(gunPitch));
    }

    # Account for plane velocity
    vn += planevn;
    ve += planeve;
    vu += planevu;

    # Calculate earth-centered velocity components
    var v1 = vu * math.cos(latRad) * math.cos(lonRad) - vn * math.sin(latRad) * math.cos(lonRad) - ve * math.sin(lonRad);
    var v2 = vu * math.sin(latRad) + vn * math.cos(latRad);
    var v3 = vu * math.cos(latRad) * math.sin(lonRad) - vn * math.sin(latRad) * math.sin(lonRad) + ve * math.cos(lonRad);

    return [v1, v2, v3];
};

var findHeadingPitch = func (v1, v2, v3, latRad, lonRad){
    var vn = -v1 * math.sin(latRad) * math.cos(lonRad) + v2 * math.cos(latRad) - v3 * math.sin(latRad) * math.sin(lonRad);
    var ve = -v1 * math.sin(lonRad) + v3 * math.cos(lonRad);
    var vu = v1 * math.cos(latRad) * math.cos(lonRad) + v2 * math.sin(latRad) + v3 * math.cos(latRad) * math.sin(lonRad);

    var heading = math.atan2(ve, vn);
    
    var v = math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2)); # Total velocity
    var pitch = math.asin(vu / v);

    # Convert rad to deg
    heading = heading * R2D;
    pitch = pitch * R2D;

    return [heading, pitch];
};

var findCartesianCoords = func (latRad, lonRad, alt){
    var x1 = (earthRadius + ftToM(alt)) * math.cos(latRad) * math.cos(lonRad);
    var x2 = (earthRadius + ftToM(alt)) * math.sin(latRad);
    var x3 = (earthRadius + ftToM(alt)) * math.cos(latRad) * math.sin(lonRad);

    return [x1, x2, x3];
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
    else if (ftToM(alt) <= 20000){
        Tb = 216.65;
        L = 0.0;
        Pb = 22632.06;
        base = 11000;
    }
    else if (ftToM(alt) <= 32000){
        Tb = 216.65;
        L = 0.0010;
        Pb = 5474.889;
        base = 20000;
    }
    else if (ftToM(alt) <= 47000){
        Tb = 228.65;
        L = 0.0028;
        Pb = 868.0187;
        base = 32000;
    }
    else if (ftToM(alt) <= 51000){
        Tb = 270.65;
        L = 0.0;
        Pb = 110.9063;
        base = 47000;
    }
    else if (ftToM(alt) <= 71000){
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
    else if (mach >= 0.7 && mach < 1.2) {
        return 0.3742 * math.pow(mach, 2) - 0.252 * mach + 0.0021;
    }
    else if (mach >= 1.2) {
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

var drag = func (alt, v1, v2, v3) {
    var vmag = math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2));

    var ae = stdAtmo(alt);
    var mach = vmag / math.sqrt(1.4 * 287.05 * (ae[0] + ae[1] * (ftToM(alt) - ae[3])));

    var drag_coef = 0.42 + machDrag(mach);
    var area = 0.000314159265359;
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

# This function will be called every time a bullet is fired, and simulates them over time
var bullet = {
    new: func (num){
        var bullet = { parents: [bullet] };

        # Get aircraft position/orentation, and calculate v components
        var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg"), getprop("/position/altitude-ft")]; # Latitude, Longitude, Altitude
        var planeOrentation = [getprop("/orientation/heading-deg"), getprop("/orientation/pitch-deg"), getprop("/orientation/roll-deg")]; # Heading deg, Pitch deg
        var planeComponents = [getprop("/velocities/speed-north-fps"), getprop("/velocities/speed-east-fps"), -getprop("/velocities/speed-down-fps")];
        var components = findVelComponents((planeOrentation[1]) * D2R,              # Plane pitch in radians
                                            planeOrentation[0] * D2R,               # Plane heading in radians
                                            planeOrentation[2] * D2R,               # Plane roll in radians
                                            gunPitch * D2R,                         # Gun pitch in radians
                                            bulletSpeed,                            # Muzzle velocity
                                            planePos[0] * D2R,                      # Latitude in radians
                                            planePos[1] * D2R,                      # Longitude in radians
                                            ftToM(planeComponents[0]),              # Plane velocity north component
                                            ftToM(planeComponents[1]),              # Plane velocity east component
                                            ftToM(planeComponents[2]));             # Plane velocity up component

        # Init bullet stuf
        bullet.bulletNum = num;
        bullet.bulletPos = planePos;

        bullet.v1 = components[0];
        bullet.v2 = components[1];
        bullet.v3 = components[2];

        # Time handling to make sure bullets are simulated in actual time, not maketimer time, in case error is accumulated between frames.
        bullet.bulletPastTime = getprop("/sim/time/elapsed-sec");
        bullet.bulletTimeDiff = 0;

        bullet.bulletSimulation = maketimer(timeStep, func { bullet.bulletSim(); });
        bullet.bulletSimulation.simulatedTime = 1;

        bullet.bulletSimulation.start();
    },

    bulletSim: func {
        # Init
        var latRad = me.bulletPos[0] * D2R;
        var lonRad = me.bulletPos[1] * D2R;
        var alt = me.bulletPos[2]; # Altitude in feet
        var mass = 0.1; # 0.1kg
        var currentTime = getprop("/sim/time/elapsed-sec");

        me.bulletTimeDiff = currentTime - me.bulletPastTime;

        var x = findCartesianCoords(latRad, lonRad, alt);
        var x1 = x[0];
        var x2 = x[1];
        var x3 = x[2];

        var magx = math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));

        var drag = drag(alt, me.v1, me.v2, me.v3);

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

        magx = math.sqrt(math.pow(x1, 2) + math.pow(x2, 2) + math.pow(x3, 2));

        # Normalize x
        var normx1 = x1 / magx;
        var normx2 = x2 / magx;
        var normx3 = x3 / magx;

        # Clamp floating point error
        if (normx1 > 1.0) { normx1 = 1.0; }
        else if (normx1 < -1.0) { normx1 = -1.0; }
        if (normx2 > 1.0) { normx2 = 1.0; }
        else if (normx2 < -1.0) { normx2 = -1.0; }
        if (normx3 > 1.0) { normx3 = 1.0; }
        else if (normx3 < -1.0) { normx3 = -1.0; }

        # Convert back into lat lon alt
        var newLat = math.asin(normx2);
        var newLon = math.atan2(normx3 / math.cos(newLat), normx1 / math.cos(newLat));
        var newAlt = magx - earthRadius;

        me.bulletPos = [newLat * R2D, newLon * R2D, mToFt(newAlt)];
        var bulletOrentation = findHeadingPitch(me.v1, me.v2, me.v3, newLat, newLon);

        # Property stuffs
        var latprop = sprintf("/payload/armament/guns/bullet[%i]/lat", me.bulletNum);
        var lonprop = sprintf("/payload/armament/guns/bullet[%i]/lon", me.bulletNum);
        var altprop = sprintf("/payload/armament/guns/bullet[%i]/alt", me.bulletNum);
        var headingprop = sprintf("/payload/armament/guns/bullet[%i]/heading", me.bulletNum);
        var pitchprop = sprintf("/payload/armament/guns/bullet[%i]/pitch", me.bulletNum);

        setprop(latprop, me.bulletPos[0]);
        setprop(lonprop, me.bulletPos[1]);
        setprop(altprop, me.bulletPos[2]);
        setprop(headingprop, bulletOrentation[0]);
        setprop(pitchprop, bulletOrentation[1]);

        me.bulletPastTime = currentTime;

        # Stop the simulation if needed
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
