# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Get aircraft position/orentation
var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg"), getprop("/position/altitude-ft")]; # Latitude, Longitude, Altitude
var planeOrentation = [getprop("/orentation/heading-deg"), getprop("/orentation/pitch-deg")]; # Heading deg, Pitch deg

# Gravity stuf
var timeStep = 0.1;
#var time = 0;
var gravity = 9.8;

var findVelComponents = func (pitch, heading, speed){
    # Convert deg to rad
    pitch = pitch * D2R;
    heading = heading * D2R;

    # Calculate components
    var vx = speed * math.cos(pitch) * math.cos(heading);
    var vy = speed * math.cos(pitch) * math.sin(heading);
    var vz = speed * math.sin(pitch);

    return [vx, vy, vz];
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

var bulletSpeed = 1050; # Initial speed in m/s

# This function will be called every time a bullet is fired, and calculate the position of them over time
var bullet = {
    new: func (num){
        var bullet = { parents: [bullet] };

        bullet.bulletNum = num;
        bullet.bulletSpeed = bulletSpeed;
        bullet.bulletOrentation = planeOrentation;
        bullet.bulletPos = planePos[:];

        bullet.bulletSimulation = maketimer(timeStep, func { bullet.bulletSim; });
        bullet.bulletSimulation.simulatedTime = 1;

        bullet.bulletSimulation.start();
    },

    bulletSim: func {
        var components = findVelComponents(me.bulletOrentation[1], me.bulletOrentation[0], me.bulletSpeed);

        # Calculating vertical component to apply gravity
        components[2] = components[2] - (gravity * timeStep);

        # Recalculate bullet orentation after adjusting due to gravity
        me.bulletOrentation = findHeadingPitch(components[0], components[1], components[2]);

        # Calculate lat/lon displacement due to speed (no air resistance yet)
        var dist = me.bulletSpeed * timeStep;

        # Dist in degrees
        dist = (dist / (111320 * math.cos(me.bulletPos[0] * D2R)));

        var newLat = math.asin(math.sin(me.bulletPos[0]) * math.cos(dist) + math.cos(me.bulletPos[0]) * math.sin(dist) * math.cos(me.bulletOrentation[0]));
        var dlon = math.atan2(math.sin(me.bulletOrentation[0]) * math.sin(dist) * math.cos(me.bulletPos[0]), math.cos(dist) - math.sin(me.bulletPos[0]) * math.sin(newLat));
        var newLon = math.mod(me.bulletPos[1] + dlon + math.pi, 2 * math.pi);

        # Calculate altitude displacement due to gravity
        var newAlt = me.bulletPos[2] + components[2] * timeStep - (1/2) * gravity * math.pow(timeStep, 2);

        me.bulletPos = [newLat, newLon, newAlt];

        print("Bullet number ", me.bulletNum);
        print("Bullet position ", me.bulletPos);
        print("Bullet orentation ", me.bulletOrentation);

        # Do the simulation
        if (me.bulletPos[2] <= 0){
            me.bulletSimulation.stop();
        }
    }
};

# The delay between firing each bullet
var bulletDelay = 0.1;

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
        firing.start();
    }

    if (getprop("controls/armament/gun-trigger") == 0){
        firing.stop();
    }
};

var getTriggerae = maketimer(0.0, getTrigger);
getTriggerae.start();
