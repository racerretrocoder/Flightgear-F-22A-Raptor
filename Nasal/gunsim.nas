# By Clash, KJ7NLL
print("REAL GUNS LETS GOOOOOOOOOO");

# Get aircraft position/orentation
var planePos = [getprop("/position/latitude-deg"), getprop("/position/longitude-deg"), getprop("/position/altitude-ft")]; # Latitude, Longitude, Altitude
var planeOrentation = [getprop("/orentation/heading-deg"), getprop("/orentation/pitch-deg")] # Heading deg, Pitch deg

# Gravity stuf
var timeStep = 0.1;
#var time = 0;
var gravity = 9.8;

var findVelComponents = func (pitch, heading, speed){
    # Convert deg to rad
    pitch = pitch * (math.pi / 180);
    heading = heading * (math.pi / 180);

    # Calculate components
    var vx = speed * math.cos(pitch) * math.cos(heading);
    var vy = speed * math.cos(pitch) * math.sin(heading);
    var vz = speed * math.sin(pitch);

    return [vx, vy, vz];
};

var findHeadingPitch = func (vx, vy, vz){
    var heading = math.atan2(vy, vx);
    
    var v = math.sqrt(vx ** 2 + vy ** 2 + vz ** 2); # Total velocity
    var pitch = math.asin(vz / v)

    # Convert rad to deg
    heading = heading * (180 / math.pi);
    pitch = pitch * (180 / math.pi)

    return [heading, pitch];
};

# Bullets start at the plane
var bulletPos = planePos[:];
var bulletOrentation = planeOrentation;
var bulletSpeed = 1050; # Initial speed in m/s

# This function will be called every time a bullet is fired, and calculate the position of them over time
var bulletSim = func (prevLat){
    var components = findVelComponents(bulletOrentation[1], bulletOrentation[0], bulletSpeed);

    # Calculating vertical component to apply gravity
    components[2] = components[2] - (gravity * timeStep);

    # Recalculate bullet orentation after adjusting due to gravity
    bulletOrentation = findHeadingPitch(components[0], components[1], components[2]);

    # Calculate lat/lon displacement
    var dist = bulletSpeed * timeStep;
    bulletPos = [];
};

maketimer(timeStep, bulletSim());