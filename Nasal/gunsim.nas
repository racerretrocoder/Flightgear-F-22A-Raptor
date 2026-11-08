# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Gravity stuf
var timeStep = 0.0; # Simulate as fast as possible - once every frame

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
    var v2 = vu * slat + vn * clat;
    var v3 = vu * clat * slon - vn * slat * slon + ve * clon;

    return [v1, v2, v3];
};

var findHeadingPitch = func (v1, v2, v3, latRad, lonRad){
    # Precompute for faster math:
    var slat = math.sin(latRad);
    var slon = math.sin(lonRad);
    var clat = math.cos(latRad);
    var clon = math.cos(lonRad);

    var vn = -v1 * slat * clon + v2 * clat - v3 * slat * slon;
    var ve = -v1 * slon + v3 * clon;
    var vu = v1 * clat * clon + v2 * slat + v3 * clat * slon;

    var heading = math.atan2(ve, vn);
    
    var v = math.sqrt(math.pow(v1, 2) + math.pow(v2, 2) + math.pow(v3, 2)); # Total velocity
    var pitch = math.asin(vu / v);

    # Convert rad to deg
    heading = heading * R2D;
    pitch = pitch * R2D;

    return [heading, pitch];
};

var findCartesianCoords = func (latRad, lonRad, alt){
    # Precompute for faster math:
    var slat = math.sin(latRad);
    var slon = math.sin(lonRad);
    var clat = math.cos(latRad);
    var clon = math.cos(lonRad);

    # Account for the earth not being round
    var eccSquared = (math.pow(6378137, 2) - math.pow(6356752.314245, 2)) / math.pow(6378137, 2);
    var N = 6378137 / math.sqrt(1 - eccSquared * math.pow(slat, 2));

    var x1 = (N + ftToM(alt)) * clat * clon;
    var x2 = (N * (1 - eccSquared) + ftToM(alt)) * slat;
    var x3 = (N + ftToM(alt)) * clat * slon;

    return [x1, x2, x3];
};

var findTargetLocal = func (targetx, targetPitch, targetHeading, targetRoll, targetLatRad, targetLonRad, pointx1, pointx2, pointx3){
    # Precompute for faster math:
    var slat = math.sin(targetLatRad);
    var slon = math.sin(targetLonRad);
    var clat = math.cos(targetLatRad);
    var clon = math.cos(targetLonRad);

    var spit = math.sin(targetPitch);
    var shed = math.sin(targetHeading);
    var srol = math.sin(targetRoll);
    var cpit = math.cos(targetPitch);
    var ched = math.cos(targetHeading);
    var crol = math.cos(targetRoll);

    var targetx1 = targetx[0];
    var targetx2 = targetx[1];
    var targetx3 = targetx[2];

    var diffx1 = pointx1 - targetx1;
    var diffx2 = pointx2 - targetx2;
    var diffx3 = pointx3 - targetx3;

    # Rotate into local coords
    var localxn = -diffx1 * slat * clon + diffx2 * clat - diffx3 * slat * slon;
    var localxe = -diffx1 * slon + diffx3 * clon;
    var localxu = diffx1 * clat * clon + diffx2 * slat + diffx3 * clat * slon;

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

    return [xTarget, yTarget, zTarget];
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

        # Account for eliptical earth
        var eccSquared = (math.pow(6378137, 2) - math.pow(6356752.314245, 2)) / math.pow(6378137, 2);
        var eccSquared2 = (math.pow(6378137, 2) - math.pow(6356752.314245, 2)) / math.pow(6356752.314245, 2);

        var p = math.sqrt(math.pow(x1, 2) + math.pow(x3, 2));
        var th = math.atan2(x2 * 6378137, p * 6356752.314245);

        # Convert back into lat lon alt
        var newLat = math.atan2(x2 + eccSquared2 * 6356752.314245 * math.pow(math.sin(th), 3), p - eccSquared * 6378137 * math.pow(math.cos(th), 3));
        var newLon = math.atan2(x3 / math.cos(newLat), x1 / math.cos(newLat));

        var N = 6378137 / math.sqrt(1 - eccSquared * math.pow(math.sin(newLat), 2));
        var newAlt = p / math.cos(newLat) - N;

        ###################### HIT CALCULATION ######################

        # Do interpolation setup
        var pointx1new = x1;
        var pointx2new = x2;
        var pointx3new = x3;

        # Check if we need to use the plane coords as the previous coords for interpolation
        if (getprop(sprintf("/payload/armament/guns/bullet[%i]/x1", me.bulletNum)) != nil) {
            var pointx1prev = getprop(sprintf("/payload/armament/guns/bullet[%i]/x1", me.bulletNum));
            var pointx2prev = getprop(sprintf("/payload/armament/guns/bullet[%i]/x2", me.bulletNum));
            var pointx3prev = getprop(sprintf("/payload/armament/guns/bullet[%i]/x3", me.bulletNum));
        }
        else {
            var pointsxprev = findCartesianCoords(me.bulletPos[0] * D2R, me.bulletPos[1] * D2R, me.bulletPos[2]);
            var pointx1prev = pointsxprev[0];
            var pointx2prev = pointsxprev[1];
            var pointx3prev = pointsxprev[2];
        }

        # Do interpolation
        var numPoints = 100;
        var hit = [0, "", nil];
        for (var i = 0; i < numPoints; i += 1) {
            var pos = (i+1) / numPoints;
            var pointx1 = (1 - pos) * pointx1prev + pos * pointx1new;
            var pointx2 = (1 - pos) * pointx2prev + pos * pointx2new;
            var pointx3 = (1 - pos) * pointx3prev + pos * pointx3new;

            # Find the position to test with the hitbox with respect to the target plane
            var pointsLocal = findTargetLocal(targetx,
                                              targetPitch * D2R,
                                              targetHeading * D2R,
                                              targetRoll * D2R,
                                              targetLat * D2R,
                                              targetLon * D2R,
                                              pointx1,
                                              pointx2,
                                              pointx3);

            # Check for hits!
            hit = hitbox.checkHit(pointsLocal[0], pointsLocal[1], pointsLocal[2]);
            if (hit[0] == 1){
                break;
            }
        }

        # Set properties for next iteration
        me.bulletPos = [newLat * R2D, newLon * R2D, mToFt(newAlt)];
        var bulletOrentation = findHeadingPitch(me.v1, me.v2, me.v3, newLat, newLon);

        var latprop = sprintf("/payload/armament/guns/bullet[%i]/lat", me.bulletNum);
        var lonprop = sprintf("/payload/armament/guns/bullet[%i]/lon", me.bulletNum);
        var altprop = sprintf("/payload/armament/guns/bullet[%i]/alt", me.bulletNum);
        var x1prop = sprintf("/payload/armament/guns/bullet[%i]/x1", me.bulletNum);
        var x2prop = sprintf("/payload/armament/guns/bullet[%i]/x2", me.bulletNum);
        var x3prop = sprintf("/payload/armament/guns/bullet[%i]/x3", me.bulletNum);
        var headingprop = sprintf("/payload/armament/guns/bullet[%i]/heading", me.bulletNum);
        var pitchprop = sprintf("/payload/armament/guns/bullet[%i]/pitch", me.bulletNum);

        setprop(latprop, me.bulletPos[0]);
        setprop(lonprop, me.bulletPos[1]);
        setprop(altprop, me.bulletPos[2]);
        setprop(x1prop, x1);
        setprop(x2prop, x2);
        setprop(x3prop, x3);
        setprop(headingprop, bulletOrentation[0]);
        setprop(pitchprop, bulletOrentation[1]);

        me.bulletPastTime = currentTime;

        # Stop the simulation if needed
        if (me.bulletPos[2] <= 0 || hit[0] == 1){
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
