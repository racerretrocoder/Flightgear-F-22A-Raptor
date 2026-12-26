# Bullet setup
var bulletSpeed = 1050; # Bullet muzzle speed in m/s
var gunPitch = 2; # Note that there are less calculations if gunPitch is == 0, since we don't care about roll
var bulletMass = 0.1; # 0.1KG
var bulletArea = 0.000314159265359;

var gunOffsetx = -0.602568;
var gunOffsety = 1.50131;
var gunOffsetz = -0.512631;

# Simulation
var grav = 9.80665;
var density = getprop("/environment/density-slugft3");

# The mpid of the currently locked aircraft
var mpid = nil;
var player = nil;

var targetAircraftPos = geo.Coord.new();
var targetAircraftOrientation = nil;
var targetAircraftVel = nil;
var myAircraftPos = geo.Coord.new();
var myAircraftOrientation = nil;
var myAircraftVel = nil;

var updateAircraftPos = func {
    if (radar.Target_Index != nil and radar.Target_Index >= 0 and radar.Target_Index < size(radar.tgts_list)) {
        mpid = misc.smallsearch(radar.tgts_list[radar.Target_Index].Callsign.getValue());
        player = props.globals.getNode("/ai/models").getChild("multiplayer", mpid);
    }
    else {
        mpid = nil;
        player = nil;
    }

    if (player != nil) {
        # Aircraft positions setup (target)
        var tgtUBodyMps = player.getValue("velocities/uBody-fps") * FT2M;
        var tgtWBodyMps = player.getValue("velocities/wBody-fps") * FT2M;

        var uwVel = math.sqrt(tgtUBodyMps*tgtUBodyMps + tgtWBodyMps*tgtWBodyMps);
        var uwAngle = math.atan2(-tgtWBodyMps, tgtUBodyMps);

        targetAircraftPos.set_xyz(player.getValue("position/global-x"), player.getValue("position/global-y"), player.getValue("position/global-z"));
        targetAircraftOrientation = [player.getValue("orientation/true-heading-deg"), player.getValue("orientation/pitch-deg"), player.getValue("orientation/roll-deg")];
        targetAircraftVel = gunsim.findVelComponents(targetAircraftOrientation[1] * D2R,
                                                     targetAircraftOrientation[0] * D2R,
                                                     targetAircraftOrientation[2] * D2R,
                                                     uwAngle,
                                                     uwVel,
                                                     targetAircraftPos.lat() * D2R,
                                                     targetAircraftPos.lon() * D2R,
                                                     0,
                                                     0,
                                                     0);

        # Aircraft positions setup (own)
        myAircraftPos.set(geo.aircraft_position());
        myAircraftOrientation = [getprop("/orientation/heading-deg"), getprop("/orientation/pitch-deg"), getprop("/orientation/roll-deg")];
        myAircraftVel = [getprop("/velocities/speed-north-fps"), getprop("/velocities/speed-east-fps"), -getprop("/velocities/speed-down-fps")];
    }
}

# Capture target velocity every captureTime
var capturedVelOld = nil;
var capturedVelTime = nil;
var captureTime = 1; # Capture acceleration over 1 second
var captureVel = maketimer(captureTime, func {
    if (player != nil) {
        capturedVelOld = targetAircraftVel;
        capturedVelTime = getprop("/sim/time/elapsed-sec");
    }
});
captureVel.simulatedTime = 1;
captureVel.start();

# Calculations
var calcDist = func (x1, y1, z1, x2, y2, z2) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var dz = z2 - z1;

    return [math.max(math.sqrt(dx*dx + dy*dy + dz*dz), 0.1), [dx, dy, dz]];
}

var calcTargetAcc = func (targetv1, targetv2, targetv3, targetPrevv1, targetPrevv2, targetPrevv3, dt) {
    var dTargetv1 = targetv1 - targetPrevv1;
    var dTargetv2 = targetv2 - targetPrevv2;
    var dTargetv3 = targetv3 - targetPrevv3;

    var targeta1 = dTargetv1 / dt;
    var targeta2 = dTargetv2 / dt;
    var targeta3 = dTargetv3 / dt;

    return [targeta1, targeta2, targeta3];
}

var findTargetFuture = func (targetx1, targetx2, targetx3, time) {
    if (capturedVelOld != nil) {
        var dt = getprop("/sim/time/elapsed-sec") - capturedVelTime;
        if (dt > 0.001) {
            var targetAcc = calcTargetAcc(targetAircraftVel[0], targetAircraftVel[1], targetAircraftVel[2], capturedVelOld[0], capturedVelOld[1], capturedVelOld[2], dt);

            var normv = math.max(math.sqrt(targetAircraftVel[0]*targetAircraftVel[0] + targetAircraftVel[1]*targetAircraftVel[1] + targetAircraftVel[2]*targetAircraftVel[2]), 0.1);

            var w1 = (targetAircraftVel[1] * targetAcc[2] - targetAircraftVel[2] * targetAcc[1]) / (normv*normv);
            var w2 = (targetAircraftVel[2] * targetAcc[0] - targetAircraftVel[0] * targetAcc[2]) / (normv*normv);
            var w3 = (targetAircraftVel[0] * targetAcc[1] - targetAircraftVel[1] * targetAcc[0]) / (normv*normv);

            var w = math.max(math.sqrt(w1*w1 + w2*w2 + w3*w3), 0.0001);

            var wCrossV1 = w2 * targetAircraftVel[2] - w3 * targetAircraftVel[1];
            var wCrossV2 = w3 * targetAircraftVel[0] - w1 * targetAircraftVel[2];
            var wCrossV3 = w1 * targetAircraftVel[1] - w2 * targetAircraftVel[0];

            var fwdSpeed = (targetAcc[0]*targetAircraftVel[0] + targetAcc[1]*targetAircraftVel[1] + targetAcc[2]*targetAircraftVel[2]) / (normv*normv);

            var futurex1 = targetx1 + (math.sin(w*time) / w) * targetAircraftVel[0] + ((1 - math.cos(w*time)) / (w*w)) * wCrossV1 + 0.5 * fwdSpeed * targetAircraftVel[0] * time*time;
            var futurex2 = targetx2 + (math.sin(w*time) / w) * targetAircraftVel[1] + ((1 - math.cos(w*time)) / (w*w)) * wCrossV2 + 0.5 * fwdSpeed * targetAircraftVel[1] * time*time;
            var futurex3 = targetx3 + (math.sin(w*time) / w) * targetAircraftVel[2] + ((1 - math.cos(w*time)) / (w*w)) * wCrossV3 + 0.5 * fwdSpeed * targetAircraftVel[2] * time*time;
            
            return [futurex1, futurex2, futurex3];
        }
    }

    return [targetx1, targetx2, targetx3];
}

var predictIntercept = func() {
    if (player == nil) {
        return nil;
    }
    var initVel = gunsim.findVelComponents(
        myAircraftOrientation[1] * D2R,
        myAircraftOrientation[0] * D2R,
        myAircraftOrientation[2] * D2R,
        gunPitch * D2R,
        bulletSpeed,
        myAircraftPos.lat() * D2R,
        myAircraftPos.lon() * D2R,
        myAircraftVel[0] * FT2M,
        myAircraftVel[1] * FT2M,
        myAircraftVel[2] * FT2M);

    var gunOffset = gunsim.calcOffset(gunOffsetx,
                                      gunOffsety,
                                      gunOffsetz,
                                      myAircraftOrientation[0] * D2R,
                                      myAircraftOrientation[1] * D2R,
                                      myAircraftOrientation[2] * D2R,
                                      myAircraftPos.lat() * D2R,
                                      myAircraftPos.lon() * D2R);

    var gunx1 = myAircraftPos.x() + gunOffset[0];
    var gunx2 = myAircraftPos.y() + gunOffset[1];
    var gunx3 = myAircraftPos.z() + gunOffset[2];

    # Find where the bullet will intercept the plane
    var distToAircraft = math.max(myAircraftPos.direct_distance_to(targetAircraftPos), 0.1);
    var dx = targetAircraftPos.x() - myAircraftPos.x();
    var dy = targetAircraftPos.y() - myAircraftPos.y();
    var dz = targetAircraftPos.z() - myAircraftPos.z();
    
    var closingSpeed1 = (initVel[0] - targetAircraftVel[0]);
    var closingSpeed2 = (initVel[1] - targetAircraftVel[1]);
    var closingSpeed3 = (initVel[2] - targetAircraftVel[2]);

    var closingSpeedBullet = (closingSpeed1 * dx + closingSpeed2 * dy + closingSpeed3 * dz) / distToAircraft;
    
    # Check if the enemy will outrun the bullets
    if (closingSpeedBullet <= 0) {
        return nil;
    }

    var timeToIntercept = distToAircraft / closingSpeedBullet;

    var intercept = findTargetFuture(targetAircraftPos.x(), targetAircraftPos.y(), targetAircraftPos.z(), timeToIntercept);
    var distToIntercept = calcDist(intercept[0], intercept[1], intercept[2], gunx1, gunx2, gunx3)[0];

    var aimpoint = intercept;

    # Determine how far is too far for a bullet (in seconds of flight time)
    var bulletRange = 3;

    # Simulate a bullet. This factor trades performance for accuracy
    var timeStep = 0.025;

    var initVelx1 = initVel[0];
    var initVelx2 = initVel[1];
    var initVelx3 = initVel[2];

    # Start simulating the bullet
    var bulletDist = 0;
    var bulletTime = 0;

    var bulletx1 = gunx1;
    var bulletx2 = gunx2;
    var bulletx3 = gunx3;

    var bulletv1 = initVelx1;
    var bulletv2 = initVelx2;
    var bulletv3 = initVelx3;

    # Get wind velocity
    var windVelneu = [-getprop("/environment/wind-from-north-fps") * FT2M, -getprop("/environment/wind-from-east-fps") * FT2M, getprop("/environment/wind-from-down-fps") * FT2M];

    # Convert wind velocity into ECEF coords
    var windVel = gunsim.findVelComponents(0, 0, 0, 0, 0, myAircraftPos.lat() * D2R, myAircraftPos.lon() * D2R, windVelneu[0], windVelneu[1], windVelneu[2]);

    while (bulletDist < distToIntercept and bulletTime <= bulletRange) {
        var bulletDrag = gunsim.drag(myAircraftPos.alt() * M2FT, bulletv1 - windVel[0], bulletv2 - windVel[1], bulletv3 - windVel[2], bulletArea, 0.295); # 0.295 hardcoded for now, ill make dynamic later
        var bulletEarthDist = math.pow(math.sqrt(bulletx1*bulletx1 + bulletx2*bulletx2 + bulletx3*bulletx3), 3);

        var bulleta1 = -1 * ((gunsim.gravity * bulletx1) / bulletEarthDist) + (bulletDrag[0] / bulletMass);
        var bulleta2 = -1 * ((gunsim.gravity * bulletx2) / bulletEarthDist) + (bulletDrag[1] / bulletMass);
        var bulleta3 = -1 * ((gunsim.gravity * bulletx3) / bulletEarthDist) + (bulletDrag[2] / bulletMass);

        bulletv1 += bulleta1 * timeStep;
        bulletv2 += bulleta2 * timeStep;
        bulletv3 += bulleta3 * timeStep;

        bulletx1 += bulletv1 * timeStep;
        bulletx2 += bulletv2 * timeStep;
        bulletx3 += bulletv3 * timeStep;

        bulletDist = calcDist(bulletx1, bulletx2, bulletx3, gunx1, gunx2, gunx3)[0];
        bulletTime += timeStep;
    }

    # If the target is out of range
    if (bulletTime > bulletRange) {
        return nil;
    }

    # Update the intercept and aimpoint to progressively increase the accuraccy of the gunsight
    intercept = findTargetFuture(targetAircraftPos.x(), targetAircraftPos.y(), targetAircraftPos.z(), bulletTime);

    aimpoint[0] = targetAircraftPos.x() + (bulletx1 - intercept[0]);
    aimpoint[1] = targetAircraftPos.y() + (bulletx2 - intercept[1]);
    aimpoint[2] = targetAircraftPos.z() + (bulletx3 - intercept[2]);
    setprop("/f22/gunsight-debug-miss-up-m", ((bulletx1 - intercept[0]) * myAircraftPos.x() + (bulletx2 - intercept[1]) * myAircraftPos.y() + (bulletx3 - intercept[2]) * myAircraftPos.z()) / math.sqrt(math.pow(myAircraftPos.x(), 2) + math.pow(myAircraftPos.y(), 2) + math.pow(myAircraftPos.z(), 2)));
    
    return aimpoint;
}

# Setup gunsight offsets
var offsety = 0;
var offsetz = 0;

setprop("/f22/gunsight-offset-y", offsety);
setprop("/f22/gunsight-offset-z", offsetz);

var gunsightOnHud = func (aimpointx1, aimpointx2, aimpointx3) {
    var hudPosLocalx = -5.83;
    var hudPosLocaly = 0;
    var hudPosLocalz = 0.3;

    var localAimPoint = gunsim.findTargetLocal(myAircraftOrientation[1],
                                               myAircraftOrientation[0],
                                               myAircraftOrientation[2],
                                               myAircraftPos.lat(),
                                               myAircraftPos.lon(),
                                               myAircraftPos.alt(), 
                                               aimpointx1,
                                               aimpointx2,
                                               aimpointx3);

    var eyePos = [getprop("/sim/current-view/z-offset-m"), getprop("/sim/current-view/x-offset-m"), getprop("/sim/current-view/y-offset-m")];
    var aimEyeDist = [localAimPoint[0] - eyePos[0], localAimPoint[1] - eyePos[1], localAimPoint[2] - eyePos[2]];

    if (aimEyeDist[0] >= -0.1) {
        return;
    }

    var t = (hudPosLocalx - eyePos[0]) / aimEyeDist[0];
    offsety = math.clamp((eyePos[1] + t * aimEyeDist[1]) - hudPosLocaly, -0.1, 0.1);
    offsetz = math.clamp((eyePos[2] + t * aimEyeDist[2]) - hudPosLocalz, -0.13, 0.05);

    setprop("/f22/gunsight-offset-y", offsety);
    setprop("/f22/gunsight-offset-z", offsetz);
    setprop("/f22/gunsight-visible", 1);
}

# Start getting aircraft positions
var update = maketimer(0, updateAircraftPos);
update.simulatedTime = 1;
update.start();

# Start the gunsight
var gunsightUpdateFreq = 0.0;
var gunsight = maketimer(gunsightUpdateFreq, func {
    var aim = predictIntercept();
    if (aim != nil) {
        # gunsightOnHud(targetAircraftPos.x(), targetAircraftPos.y(), targetAircraftPos.z()); # Really cool test btw
        gunsightOnHud(aim[0], aim[1], aim[2]);
    } else {
        setprop("/f22/gunsight-visible", 0); # Turn off the gunsight if out of range
    }
    } );
gunsight.simulatedTime = 1;

var start = func {
    if (getprop("controls/armament/master-arm") == 1 and getprop("/controls/armament/stick-selector") == 1) {
        gunsight.start();
    }
    else {
        # Stop showing the gunsight
        gunsight.stop();
        setprop("/f22/gunsight-visible", 0);
    }
}

setlistener("/controls/armament/master-arm", start);
setlistener("/controls/armament/stick-selector", start);
