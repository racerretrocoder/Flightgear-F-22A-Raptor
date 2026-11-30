print("LOADING Missiles, Bombs and more!: missile.nas .");
################################################################################
#
#             Customized MISSILE MANAGER for the F-22
#       this file is all the code for missiles
#       Thanks to the mirage 2000 developers.
#       This code is modifed for emersary damage support. Flare detection added, Crater spawner, Missile alert sender, 
#       This code is majorly edited by Phoenix
################################################################################
setprop("f22/mslv",0);
# If you want to have missile flight data print out into the console set this to 1
var debugflight = 1;
# if you want to print messages into the console that relate to missile flight, set this to 1
var debugmessages = 0;
# If you want status on missile alert, and status on releasing, and it hitting set this to 1
var debugsysmessages = 0;
# if you want to have debug chaff and flare detection be displayed in the game set this to 1
var flaremsg = 0;
var extradebug = 0;

var hitqueue = std.Vector.new(["hits"]);

var inflight = func() {
    setprop("payload/armament/inflight",1);
}
inflighttimer = maketimer(0.3,inflight);
inflighttimer.start();

var oppfunc = func(heading) {
  if (heading != nil) {
    var opposite = 0;
    if (heading == 0) {
      opposite == 180;
    } elsif (heading > 0) {
      opposite = heading - 180;
    } else {
      opposite = heading + 180
    }
    if (opposite < 0) {
      opposite = opposite + 360;
    }
    #print("oppfunc: ",opposite);
    return opposite;
  } else {
    #print("oppfunc(heading) - heading cant be nil!");
    return 0;
  }
}


# How to install Missiles onto your plane!
# First and for most your going to need damage installed on it
# Secondly Follow the install instructions to setup the missile pylons and weapon controller,   (ext_pylons.nas, weapons.nas)
# extpylons is used to see what and how many missiles we have left
# weapons.nas is just used to make the user be able to shoot the missiles

var AcModel        = props.globals.getNode("sim/model/F-22", 1);
var OurHdg         = props.globals.getNode("orientation/heading-deg");
var OurRoll        = props.globals.getNode("orientation/roll-deg");
var OurPitch       = props.globals.getNode("orientation/pitch-deg");
var fox2_unique_id = -100;
var MPMessaging    = props.globals.getNode("/payload/armament/msg", 1);
MPMessaging.setBoolValue(0); # this thing here set the Damage to off on spawn!
var g_fps        = 9.80665 * M2FT;
var slugs_to_lbs = 32.1740485564;
var const_e = 2.71828183;
var MISSILE = {
    new: func(p=0, x=0, y=0, z=0, type="nothing"){
        
        var m = { parents : [MISSILE] };
        # Args: p = Pylon.
        # m.status :
        # -1 = stand-by
        # 0 = searching
        # 1 = locked
        # 2 = fired
        m.status            = 0;
        setprop("/controls/armament/missile/status",0);
        # m.free :
        # 0 = status fired with lock
        # 1 = status fired but having lost lock.
        # All of these variables are per missile
        m.free              = 0;
        #m.prop              = AcModel.getNode("systems/armament/missile/").getChild("msl", 0 , 1);
        #m.PylonIndex        = m.prop.getNode("pylon-index", 1).setValue(p);
        m.NameOfMissile     = getprop("sim/weight["~ p ~"]/selected");
        m.PylonIndex        = p;
        m.ID                = p;
        m.pylon_prop        = props.globals.getNode("sim/").getChild("weight", p);
        m.Tgt               = nil;
        m.TgtValid          = nil;
        m.TgtLon_prop       = nil;
        m.TgtLat_prop       = nil;
        m.TgtAlt_prop       = nil;
        m.TgtHdg_prop       = nil;
        m.update_track_time = 0;
        m.StartTime         = 0;
        m.seeker_dev_e      = 0; # seeker elevation, deg.
        m.seeker_dev_h      = 0; # seeker horizon, deg.
        m.curr_tgt_e        = 0;
        m.curr_tgt_h        = 0;
        m.init_tgt_e        = 0;
        m.init_tgt_h        = 0;
        m.target_dev_e      = 0; # target elevation, deg.
        m.target_dev_h      = 0; # target horizon, deg.
        m.track_signal_e    = 0; # seeker deviation change to keep constant angle (proportional navigation),
        m.track_signal_h    = 0; # this is directly used as input signal for the steering command.
        m.t_coord           = geo.Coord.new().set_latlon(0, 0, 0);
        m.last_t_coord      = m.t_coord;
        #m.next_t_coord      = m.t_coord;
        m.direct_dist_m     = nil;
        m.diveToken      = 0; #this is for cruise missile. when the token is 1, the dive can start....
        m.total_speed_ft = 1;
        m.vApproch       = 1;
        m.tpsApproch     = 0;
        m.nextGroundElevation = 0; # next Ground Elevation in 2 dt
        # missile specs:
        m.missile_model     = getprop("controls/armament/missile/address");
        m.missile_NoSmoke   = getprop("controls/armament/missile/addressNoSmoke");
        m.missile_Explosion = getprop("controls/armament/missile/addressExplosion");
        m.missile_fov_diam  = getprop("controls/armament/missile/detection-fov-deg");
        m.missile_fov       = m.missile_fov_diam / 2;
        m.max_detect_rng    = getprop("controls/armament/missile/max-detectionrngnm");
        m.max_seeker_dev    = getprop("controls/armament/missile/track-max-deg") / 2;
        m.force_lbs         = getprop("controls/armament/missile/thrust-lbs");
        m.pitbullrngm         = getprop("controls/armament/missile/pbrange");
        m.pitbull = 0;
        m.force_lbs_stage2    = getprop("controls/armament/missile/thrust-lbs-stage-2");
        m.thrust_duration   = getprop("controls/armament/missile/thrust-duration-sec");
        m.thrust_duration_stage2 = getprop("controls/armament/missile/thrust-duration-sec-stage2");
        m.weight_launch_lbs = getprop("controls/armament/missile/weight-launch-lbs");
        m.weight_whead_lbs  = getprop("controls/armament/missile/weight-warhead-lbs");
        m.cd                = getprop("controls/armament/missile/drag-coeff");
        m.eda               = getprop("controls/armament/missile/drag-area");
        m.max_g             = getprop("controls/armament/missile/max-g");
        m.maxExplosionRange = getprop("controls/armament/missile/maxExplosionRange");
        m.maxSpeed          = getprop("controls/armament/missile/maxspeed");
        m.Life              = getprop("controls/armament/missile/life"); # the amount of time before the missile arms its self distruct speed. when the flight time is greater than this, missile enables it to destroy itself when its speed gose below the listed speed (mach)
        m.SDspeed           = getprop("controls/armament/missile/sdspeed");        
        # for messaging but also for the missile's detection capability (not implemented Yet)
        m.fox               = getprop("controls/armament/missile/fox");
        m.reacquire         = getprop("controls/armament/missile/reacquire");
        m.rail              = getprop("controls/armament/missile/rail");
        m.cruisealt         = getprop("controls/armament/missile/cruise_alt");
        m.flareres          = getprop("controls/armament/missile/flareres");
        m.isbomb            = getprop("controls/armament/missile/isbomb");
        m.eject             = getprop("controls/armament/missile/chute");
        m.ignitedelay       = getprop("controls/armament/missile/ignitedelay");
        m.vector_thrust     = getprop("controls/armament/missile/thrustvectoring");
        m.haswings          = 0; # getprop("controls/armament/missile/thrustvectoring");
        m.notch             = 1; # getprop("controls/armament/missile/notch"); # defaults to one
        m.notchthresh       = 1; # getprop("controls/armament/missile/notchthresh"); # defaults to one
        m.messagesent       = 0;
        m.drop_time         = 0;    
        m.deploy_time       = 0;  
        m.last_coord        = nil;
        m.unique_id         = -100;  # For missile alert to give each missile a number
        m.targetcallsign    = "nothingatall"; # nothing
        m.isradarmissile    = 0;   # again, for missile alert sender to let our target know if this is radar or heat missile
        m.eject_speed       = 0;
        m.old_flare         = 0;  # used for counter messures
        m.old_chaff         = 0;  # used for counter messures
        m.cmsalt            = 0;
        m.cmslat            = 0;
        m.cmslon            = 0;
        m.cmsvariation      = 45; # The azimuth (full size will be multiplayed by 2) in which the missile thinks the target is heading toward it
        m.cmsfool           = 0;
        m.gpslat            = 0;
        m.gpslon            = 0;
        m.gpsalt            = 0;
        m.gpstarget         = 0;
        m.armsd             = 0;
        m.altcontrol        = 0;
        m.missed            = 0;
        m.lastlat           = 0;
        m.lastlon           = 0;
        m.lastalt           = 0;
        m.notched           = 1;
        m.losttrack         = 0;
        m.GLOAD             = 1;
        m.density_alt_diff  = 0;
        m.energyBleedKt     = 0;
        m.f_lbs             = 0;
        
        
       # m.ccip_altC = 0;
       # m.ccip_dens = 0;
       # m.ccip
        # Find the next index for "models/model" and create property node.
        # Find the next index for "ai/models/missile" and create property node.
        # (M. Franz, see Nasal/tanker.nas)
        var n = props.globals.getNode("models", 1);
        for(var i = 0 ; 1 ; i += 1)
        {
            if(n.getChild("model", i, 0) == nil)
            {
                break;
            }
        }
        m.model = n.getChild("model", i, 1);
        var n = props.globals.getNode("ai/models", 1);
        for(var i = 0 ; 1 ; i += 1)
        {
            if(n.getChild("missile", i, 0) == nil)
            {
                break;
            }
        }
        m.ai = n.getChild("missile", i, 1);
        m.ai.getNode("valid", 1).setBoolValue(1);
        var id_model = m.missile_NoSmoke; # start with no smoke
        m.model.getNode("path", 1).setValue(id_model);
        m.life_time = 0;
        
        # create the AI position and orientation properties.
        m.latN   = m.ai.getNode("position/latitude-deg", 1);
        m.lonN   = m.ai.getNode("position/longitude-deg", 1);
        m.altN   = m.ai.getNode("position/altitude-ft", 1);
        m.hdgN   = m.ai.getNode("orientation/true-heading-deg", 1);
        m.pitchN = m.ai.getNode("orientation/pitch-deg", 1);
        m.rollN  = m.ai.getNode("orientation/roll-deg", 1);
        
        # And other AI nodes
        m.trueAirspeedKt  = m.ai.getNode("velocities/true-airspeed-kt", 1);
        m.verticalSpeedFps = m.ai.getNode("velocities/vertical-speed-fps", 1);
        m.myMissileNameProperty = m.ai.getNode("name", 1);
        m.myMissileNameProperty.setValue(m.NameOfMissile);
        m.myPropertyCallsign = m.ai.getNode("callsign", 1);
        m.myPropertyCallsign.setValue("");
        ######## RADAR STUFF ########
        m.inPropertyRange = m.ai.getNode("radar/in-range", 1);
        m.inPropertyRange.setValue(1);
        m.myPropertyRange = m.ai.getNode("radar/range-nm", 1);
        m.myPropertyRange.setValue(0);
        m.myPropertybearing = m.ai.getNode("radar/bearing-deg", 1);
        m.myPropertybearing.setValue(0);
        m.myPropertyelevation = m.ai.getNode("radar/elevation-deg", 1);
        m.myPropertyelevation.setValue(0);
        
        m.ac      = nil;
        m.coord   = geo.Coord.new().set_latlon(0, 0, 0);
        m.s_down  = nil;
        m.s_east  = nil;
        m.s_north = nil;
        m.alt     = nil;
        m.pitch   = 0;
        m.hdg     = nil;
        m.speed_mach = 0; # Global variable for sendinflight
        m.last_dt = 0;
        #SwSoundOnOff.setValue(1);
        #settimer(func(){ SwSoundVol.setValue(vol_search); m.search() }, 1);
        return MISSILE.active[m.ID] = m;
    },





    # this is the dl function : to delete the object when it's not needed anymore
    del: func(){
        me.model.remove();
        me.ai.remove();
        if(me.free == 1 and me.Tgt != nil)
        {
            # just say Missed if it didn't explode
            var phrase = me.NameOfMissile ~ " Report : Missed";
            if(MPMessaging.getValue() == 1)
            {
                damage.damageLog.push(phrase);
            }
            else
            {
                setprop("/sim/messages/atc", phrase);
            }
        }
        delete(MISSILE.active, me.ID);
    },
    
    
	rho_sndspeed: func(altitude){
    # Calculate density of air: rho
    # at altitude (ft), using standard atmosphere,
    # standard temperature T and pressure p.
    var T = 0;
    var p = 0;
    if(altitude < 36152)
    {
        # curve fits for the troposphere
        T = 59 - 0.00356 * altitude;
        p = 2116 * math.pow( ((T + 459.7) / 518.6), 5.256 );
    }
    elsif(altitude > 36152 and altitude < 82345)
    {
        # lower stratosphere
        T = -70;
        p = 473.1 * math.pow(const_e, 1.73 - (0.000048 * altitude) );
    }
    else
    {
        # upper stratosphere
        T = -205.05 + (0.00164 * altitude);
        p = 51.97 * math.pow( ((T + 459.7) / 389.98) , -11.388 );
    }
    var rho = p / (1718 * (T + 459.7));

    # calculate the speed of sound at altitude
    # a = sqrt ( g * R * (T + 459.7))
    # where:
    # snd_speed in feet/s,
    # g = specific heat ratio, which is usually equal to 1.4
    # R = specific gas constant, which equals 1716 ft-lb/slug/R
    var snd_speed = math.sqrt( 1.4 * 1716 * (T + 459.7) );

    return [rho, snd_speed];
	},

    getTypeID: func(mslname) {
        var typeID = 0;
        if(mslname == "Aim-260"){typeID = 53;}
        if(mslname == "Aim-120"){typeID = 52;}
        if(mslname == "Aim-7"){typeID = 55;}
        if(mslname == "Aim-9x"){typeID = 98;}
        if(mslname == "GBU-39"){typeID = 35;}  # Missile definitions   
        if(mslname == "JDAM"){typeID = 35;}  
        if(mslname == "Aim-9m"){typeID = 69;}  
        if(mslname == "AGM-154"){typeID = 4;}
        if(mslname == "AGM-84"){typeID = 1;}         
        if(mslname == "AGM-88"){typeID = 2;}    
        if(mslname == "AGM-65"){typeID = 58;}
        if(mslname == "eject"){typeID = 93;} # Ejected Pilot Model
        return typeID;
    },

    getMslRadType: func(mslname) {
        var radar = 0;
        if(mslname == "Aim-260"){radar = 1;}
        if(mslname == "Aim-120"){radar = 1;}
        if(mslname == "Aim-7"){radar = 1;}
        if(mslname == "Aim-9x"){radar = 0;}
        if(mslname == "GBU-39"){radar = 2;}  # Missile definitions   
        if(mslname == "JDAM"){radar = 2;}  
        if(mslname == "Aim-9m"){radar = 0;}  
        if(mslname == "AGM-154"){radar = 2;}
        if(mslname == "AGM-84"){radar = 2;}         
        if(mslname == "AGM-88"){radar = 2;}    
        if(mslname == "AGM-65"){radar = 2;}
        if(mslname == "eject"){radar = 0;} # Ejected Pilot Model
        return radar;
    },

    # This function is the way to reload the 3D model : 1)fired missile with smoke, 2)fired missile without smoke, 3)Exploding missile
    reload_model: func(path){
        # Delete the current model
        me.model.remove();
        
        # Find the new model index
        var n = props.globals.getNode("models", 1);
        for(var i = 0 ; 1 ; i += 1)
        {
            if(n.getChild("model", i, 0) == nil)
            {
                break;
            }
        }
        me.model = n.getChild("model", i, 1);
        
        # Put value in model :
        me.model.getNode("path", 1).setValue(path);
        me.model.getNode("latitude-deg-prop", 1).setValue(me.latN.getPath());
        me.model.getNode("longitude-deg-prop", 1).setValue(me.lonN.getPath());
        me.model.getNode("elevation-ft-prop", 1).setValue(me.altN.getPath());
        me.model.getNode("heading-deg-prop", 1).setValue(me.hdgN.getPath());
        me.model.getNode("pitch-deg-prop", 1).setValue(me.pitchN.getPath());
        me.model.getNode("roll-deg-prop", 1).setValue(me.rollN.getPath());
        me.model.getNode("load", 1).remove();
    },

    # this function is to convert for the missile from aircraft coordinate to absolute coordinate
    release: func(){


        # gps targeting check (This must run only once)
        if (getprop("controls/radar/weaponcoords") == 1 and me.isbomb == 1) {
            me.gpstarget = 1;
            me.gpslat = getprop("controls/radar/gpslock/lat");
            me.gpslon = getprop("controls/radar/gpslock/lon");
            me.gpsalt = getprop("controls/radar/gpslock/alt");
            screen.log.write("Weapon released useing GPS!");
        }
        me.status = 2;
        #me.animation_flags_props();
        
        # Get the A/C position and orientation values.
        me.ac = geo.aircraft_position();
        var ac_roll  = getprop("orientation/roll-deg");
        var ac_pitch = getprop("orientation/pitch-deg");
        var ac_hdg   = getprop("orientation/heading-deg");
        # From missile-code
		if (getprop("sim/flight-model") == "jsb") {
			# currently not supported in Yasim
			me.density_alt_diff = getprop("fdm/jsbsim/atmosphere/density-altitude") - me.ac.alt()*M2FT;
		}

        # Compute missile initial position relative to A/C center,
        # following Vivian's code in AIModel/submodel.cxx .
        var in = [0, 0, 0];
        var trans = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
        var out = [0, 0, 0];
        
        in[0] = me.pylon_prop.getNode("offsets/x-m").getValue() * M2FT;
        in[1] = me.pylon_prop.getNode("offsets/y-m").getValue() * M2FT;
        in[2] = me.pylon_prop.getNode("offsets/z-m").getValue() * M2FT;
        
        # Pre-process trig functions:
        cosRx = math.cos(-ac_roll * D2R);
        sinRx = math.sin(-ac_roll * D2R);
        cosRy = math.cos(-ac_pitch * D2R);
        sinRy = math.sin(-ac_pitch * D2R);
        cosRz = math.cos(ac_hdg * D2R);
        sinRz = math.sin(ac_hdg * D2R);
        
        # Set up the transform matrix:
        trans[0][0] =  cosRy * cosRz;
        trans[0][1] =  -1 * cosRx * sinRz + sinRx * sinRy * cosRz;
        trans[0][2] =  sinRx * sinRz + cosRx * sinRy * cosRz;
        trans[1][0] =  cosRy * sinRz;
        trans[1][1] =  cosRx * cosRz + sinRx * sinRy * sinRz;
        trans[1][2] =  -1 * sinRx * cosRx + cosRx * sinRy * sinRz;
        trans[2][0] =  -1 * sinRy;
        trans[2][1] =  sinRx * cosRy;
        trans[2][2] =  cosRx * cosRy;
        
        # Multiply the input and transform matrices:
        out[0] = in[0] * trans[0][0] + in[1] * trans[0][1] + in[2] * trans[0][2];
        out[1] = in[0] * trans[1][0] + in[1] * trans[1][1] + in[2] * trans[1][2];
        out[2] = in[0] * trans[2][0] + in[1] * trans[2][1] + in[2] * trans[2][2];
        
        # Convert ft to degrees of latitude:
        out[0] = out[0] / (366468.96 - 3717.12 * math.cos(me.ac.lat() * D2R));
        
        # Convert ft to degrees of longitude:
        out[1] = out[1] / (365228.16 * math.cos(me.ac.lat() * D2R));
        
        # Set submodel initial position:
        var alat = me.ac.lat() + out[0];
        var alon = me.ac.lon() + out[1];
        var aalt = (me.ac.alt() * M2FT) + out[2];


        me.latN.setDoubleValue(alat);
        me.lonN.setDoubleValue(alon);
        me.altN.setDoubleValue(aalt);
        me.hdgN.setDoubleValue(ac_hdg);
        
        if (me.eject != 1) {
            me.rollN.setDoubleValue(ac_roll);
            me.pitchN.setDoubleValue(ac_pitch);
        } else {
            me.rollN.setDoubleValue(0);
            me.pitchN.setDoubleValue(-90);
        }
        
        
        me.coord.set_latlon(alat, alon, me.ac.alt());
        
        me.model.getNode("latitude-deg-prop", 1).setValue(me.latN.getPath());
        me.model.getNode("longitude-deg-prop", 1).setValue(me.lonN.getPath());
        me.model.getNode("elevation-ft-prop", 1).setValue(me.altN.getPath());
        me.model.getNode("heading-deg-prop", 1).setValue(me.hdgN.getPath());
        me.model.getNode("pitch-deg-prop", 1).setValue(me.pitchN.getPath());
        me.model.getNode("roll-deg-prop", 1).setValue(me.rollN.getPath());
        me.model.getNode("load", 1).remove();
        
        # Get initial velocity vector (aircraft):
        me.s_down = getprop("velocities/speed-down-fps");
        me.s_east = getprop("velocities/speed-east-fps");
        me.s_north = getprop("velocities/speed-north-fps");
        
        me.alt = aalt;
        me.pitch = ac_pitch;
        me.hdg = ac_hdg;
        
        #me.smoke_prop.setBoolValue(1);
        #SwSoundVol.setValue(0);
        #settimer(func(){ HudReticleDeg.setValue(0) }, 2);
        #interpolate(HudReticleDev, 0, 2);
        
        # set up Missile uni ID

        fox2_unique_id += 1;
		if (fox2_unique_id >100) fox2_unique_id = -100;
        me.unique_id = fox2_unique_id;


        me.StartTime = props.globals.getNode("/sim/time/elapsed-sec", 1).getValue();
        var target = me.Tgt;
        if (target == nil or me.gpstarget == 1) {
            var phrase =  me.fox ~ " at Nothing / GPS Coordnites. Release " ~ me.NameOfMissile; #Missile shot
            me.fox = "Fox 1";  # Set only for proximity detect to fire missile with out lock and relock if target is back.
            if (debugmessages == 1) {
               print(phrase);
            }
        } else {
            var phrase =  me.fox ~ " at " ~ me.Tgt.get_Callsign() ~ ". Release " ~ me.NameOfMissile; #Missile shot
            if (getprop("payload/armament/oldmsg") == 1){
                setprop("sim/multiplay/chat", phrase);
            }
            me.targetcallsign = me.Tgt.get_Callsign();
            if (debugmessages == 1) {
               print(phrase);
               print("Missile away!");
            }
        }

        
        if(MPMessaging.getValue() == 1) {
            damage.damageLog.push(phrase);
        }
        else {
           screen.log.write(phrase);
        }
        me.update();
    },


checkflares: func() {
var enabled = 0;
var flare = "rotors/main/blade[3]/flap-deg";
var chaff = "rotors/main/blade[3]/position-deg";
# Updated Version 3
# First lets avoid having a nil in our variable.
if (me.Tgt != nil) {
    var bandit = me.Tgt.get_Callsign();
    # There is a target
    # Lets search for him
    #misc.search(bandit); # TODO - deprecate this
    
        var bandit = me.Tgt.get_Callsign();
        var targetmpid = misc.smallsearch(bandit); # replace with this
    var tgtflare = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/rotors/main/blade[3]/flap-deg");
    var tgtchaff = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/rotors/main/blade[3]/position-deg");

    var tgtalt = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/position/altitude-ft");
    var tgtlon = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/position/longitude-deg");
    var tgtlat = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/position/latitude-deg");
    me.lastlat = tgtlat;
    me.lastlon = tgtlon;
    me.lastalt = tgtalt;
    var isfox2 = 0;

    if (tgtflare != me.old_flare or tgtchaff != me.old_chaff) { # Flares are being realeased and / or have changed!
        # What kind of missile are we? i forgot
        # sort it based on proper counter messares
        if (me.fox == "Fox 2") {
            if (me.direct_dist_m < 18520) { # Missile will only be able to be fooled at 5 miles distance
                if (tgtflare != me.old_flare) {
                    enabled = 1;
                    var isfox2 = 1;
                }
            }
        } elsif (me.fox == "Fox 3") {
            if (me.direct_dist_m < 18520 or me.pitbull == 1) { # 10 miles
                if (tgtchaff != me.old_chaff) {
                    enabled = 1;
                }
            } 
        } else {
            if (me.eject == 1) {
                return 0;
            } elsif (me.direct_dist_m < 6874) {
                # cant determine counter messure type
                enabled = 1;
            }
        }
        # Determine target orientation
        # If we are directly at the target, reduce there counter messure effectiveness (simply increase resistance)
        var isinfront = 0;
        var mslheading = me.hdg;
        var targetheading = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/orientation/true-heading-deg");
        var oppmissile = oppfunc(mslheading);
        var headingvariation = me.cmsvariation;
        var hdgplus = oppmissile + headingvariation;
        var hdgmins = oppmissile - headingvariation;
        var tgtn2 = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/engines/n2");
        if (tgtn2 == nil) {
            tgtn2 = 95;
        }
        if (debugsysmessages == 1) {
            print("checkflares(): targetheading: ",targetheading);
            print("checkflares(): missilehdg: ",mslheading);
            print("checkflares(): oppmissile: ",oppmissile);
        }
        # simple infront logic
        if (targetheading > hdgmins and targetheading < hdgplus and isfox2 == 0) {
            if (debugsysmessages == 1) {
                print("--- Missile detected to be in front of target! ---");
            }
            if (flaremsg == 1) {
            screen.log.write("DEBUG: MISSILE IN FRONT OF TARGET! INCREASE HIT CHANCE");
            }
            var isinfront = isinfront + 0.4; # decrease flare fool chance
        }
        if (isfox2 == 1) {
            # check engine
            if (tgtn2 > 99) {
                # decrease flare fool chance because the engines are hot!
                var isinfont = isinfront + 0.4;
                if (flaremsg == 1) {
                    screen.log.write("DEBUG: TARGETS ENGINE IS VERY HIGH AND HOT!!");
                }
            }
        } 

        # determine if missile intercept on 6 or 12 of target
        # var newnumber = me.flareres + isinfront + notched;
        if (isfox2 == 1) {
            var newnumber = me.flareres;
        } else {
            var newnumber = me.flareres + isinfront;
        }
        var num2 = rand() < (1-newnumber);

        if (debugsysmessages == 1) {
            print("cms resistance number:");
            print(num2);
        }
        if (flaremsg == 1) {
            screen.log.write("DEBUG: CMS Detected");
        }
        if (enabled == 1) { # the correct counter messure was deployed
            if (flaremsg == 1) {
                screen.log.write("DEBUG: missile can now detect counter messures");
            }
            # Where in range. see whats up
            if (num2 == 1) {
                if (debugsysmessages == 1) {
                    print("Missile saw the flare!");
                }

                me.cmslat = tgtlat;
                me.cmslon = tgtlon;
                me.cmsalt = tgtalt;
                me.reset_steering();
                me.free = 1;
                me.cmsfool = 1;
                if (debugmessages == 1) {
                    print("Missile gave up and decided to miss due to flare / chaff.");
                }
                var phrase = me.NameOfMissile ~ " Report : Fooled by enemy's Countermessures and missed.";
                if (getprop("payload/armament/oldmsg") == 1) {
                    setprop("sim/multiplay/chat", phrase);
                }
                if(MPMessaging.getValue() == 1) {
                    damage.damageLog.push(phrase);
                    if (getprop("f22/debug")) {
                        setprop("/sim/messages/atc", "Missile missed due to chaff and flares");
                    }
                    setprop("/sim/messages/atc", "Missile missed due to chaff and flares");
                    me.missed = 1;
                }
                else {
                    setprop("/sim/messages/atc", phrase);
                }
            }
            # reset variables
            if (tgtchaff != me.old_chaff) {
                me.old_chaff = tgtchaff;
            }
            if (tgtflare != me.old_flare) {
                me.old_flare = tgtflare;
            }
        }
    } else {
        if (debugsysmessages == 1) {
            print("Flare detect: There are no deployed flares");
        }
    }
} else {
        if (debugsysmessages == 1) {
            print("Flare detect: there is no target. Not searching for flares");
        }
    }
},



sendinflight: func(call,lat,lon,alt,hdg,ptch,speed,unique,deleted,tid){
    # Missile alert sender/missile smoke over damage MP
    # call: Integer if target is being tracked
    # lat: Missile actual lat location
    # lon: Missile actual lon location
    # alt: Missile actual altitude (alt-ft)
    # hdg: Missile actual bearing (bearing-true)
    # ptch: Missile actual pitch (deg)
    # speed: Missile actual speed (MACH)
    # unique: Missile Magic number
    # deleted: Is this missile deleted?
    # tid: Missile damage.nas TypeID
    if(getprop("payload/armament/msg") and getprop("payload/armament/inflight") == 1) {
        if(me.free == 1) {
            if (debugsysmessages == 1) {
                print("Missile is currently free, sendinflight()"); 
            }
            # return;
        }
        if (debugsysmessages == 1) {
            print("Unique ID: ");
            print(unique);
        }
        if(tid == 0) { # where not given a typeID
            typeID = me.getTypeID(me.NameOfMissile);
            me.isradarmissile = me.getMslRadType(me.NameOfMissile);
        } else {
            typeID = tid;
        }
        var msg = notifications.ArmamentInFlightNotification.new("mfly", unique, deleted?damage.DESTROY:damage.MOVE, damage.DamageRecipient.typeID2emesaryID(typeID));
        var altM = alt*FT2M;
        msg.Position.set_latlon(lat,lon,altM);
        #if (me.isradarmissile != 0 and me.free == 0) {
        #    # notch code
        #    # radar.notchdelock = func(threshold=1, chance=0.75, heading, contactheading)
        #    if (call == 1) {
        #        var callsign = me.targetcallsign;
#           MOVED TO CHAFF AND FLARE CHECK   
        #    }
        #}
        if (me.isradarmissile != 0 and getprop("controls/jammer/status") == 0){
            if (me.pitbullrngm != 0) {
                if (me.pitbull == 1){
                    if (me.messagesent == 0){
                        screen.log.write("" ~ me.NameOfMissile ~ ": Pitbull");
                        me.messagesent = 1;
                    }
                    if (me.losttrack == 0) {
                        msg.Flags = 1;#ready
                    } else {
                        msg.Flags = 0; # notched, missile lost track, dont send a pitbull
                    }

                } else {
                msg.Flags = 0;#not ready         
            }
            } else {
                msg.Flags = 1;#bit # Radar is there
            }

        } else {
            msg.Flags = 0;#bit # Radar isnt' there
        }

        msg.Flags = bits.set(msg.Flags, 1); # engine is running. Show the missile smoke even after engine ran out of fuel for now
        
        # Add this to the line if its semi active (todo) msg.Flags = bits.set(msg.Flags, 2);
        msg.IsDistinct = !deleted; # The missile is "Not" to be deleted
        if (call == 1) {
            #print(me.Tgt.get_Callsign());
            var callsign = me.targetcallsign;
        } else {
            var callsign = ""; 
        }
        msg.RemoteCallsign = callsign; # send missile alert warning to whom
        msg.UniqueIndex = ""~typeID~unique; # tid and the current missile number
        msg.Pitch = ptch; # simple
        msg.Heading = hdg; # simple
        msg.u_fps = speed; # simple
        #msg.isValid();
        notifications.geoBridgedTransmitter.NotifyAll(msg); # send
        if (debugsysmessages == 1) {
            print("Missile alert sent successfully");
        }
        setprop("payload/armament/inflight",0); # This is to prevent from overloading the multiplayer
        # Note chaff and flares are NOT computed here
        #sendinflight
    }
},


broddamage: func (cs,dist,msl) {
    # Seperate brodcast damage
    if(msl == "Aim-260"){msl="Aim-120";typeID = 53;}
    if(msl == "Aim-120"){msl="Aim-120";typeID = 52;}
    if(msl == "Aim-7"){msl="Aim-7";typeID = 55;}
    if(msl == "Aim-9x"){msl="Aim-9x";typeID = 98;}
    if(msl == "GBU-39"){msl="GBU-39";typeID = 35;}  # Missile definitions   
    if(msl == "JDAM"){msl="JDAM";typeID = 35;}  
    if(msl == "JDAM"){msl="JDAM";typeID = 6;}  
    if(msl == "Aim-9m"){msl="Aim-9m";typeID = 69;}  
    if(msl == "AGM-84"){msl="AGM-84";typeID = 1;}  
    if(msl == "AGM-154"){msl="AGM-154";typeID = 4;}       
    if(msl == "AGM-88"){msl="AGM-88";typeID = 2;}    
    if(msl == "AGM-65"){msl="AGM-65";typeID = 58;}
    if(msl == "TB-01"){msl="TB-01";typeID = 35;}
    if(msl == "eject"){msl="eject";typeID = 93;}
    var msg = notifications.ArmamentNotification.new("mhit", 4, damage.DamageRecipient.typeID2emesaryID(typeID));
    msg.RelativeAltitude = 0;
    msg.Bearing = 90;
    msg.Distance = dist;  # this has been buging alot. so if it hits itll hit good. if not then no hit good
    msg.RemoteCallsign = cs;
    damage.damageLog.push(sprintf("You hit "~cs~" with "~msl~" at %.1f meters", dist));
    #notifications.hitBridgedTransmitter.NotifyAll(msg); instead append the msg to a vector and execute it one by one
    hitqueue.append(msg);
},


# craters
	sendCrater: func (lat,lon,alt,sizeae,hdg,static,typeID,except="") {
		var uni = int(rand()*15000000);
		var msg = notifications.StaticNotification.new("stat", uni, 1, sizeae);
        var altM = alt * FT2M;
        msg.Position.set_latlon(lat,lon,altM); # TODO: Check altM units and make sure they are correct.
        var info = geodinfo(lat,lon);
        if (info == nil) {
			print("Nil, Regular ground");
        } elsif (info[1] == nil) {
			print("Building go bye bye!!");
            var static2 = geo.put_model(getprop("payload/armament/models") ~ "bomb_hit_smoke.xml", me.coord.lat(), me.coord.lon());
		} elsif (!info[1].solid) {
		 	print("Splash!");
		} else {
			print("Regular ground");
		}
        msg.IsDistinct = 0;
        msg.Heading = hdg;
		damage.statics["obj_"~uni] = [static,lat,lon,altM,hdg,sizeae];
        if (info != nil) {
            if (info[1] == nil) {
                damage.statics["obj_"~uni] = [static2,lat,lon,altM,hdg,sizeae];
            }
        }
        # make this a hit send too
        #notifications.hitBridgedTransmitter.NotifyAll(msg);
        hitqueue.append(msg);

        #
        # Damage all players around location (Set a limit of 5 miles)
        #

        # This code needs fixing and a new location

        var list = props.globals.getNode("/ai/models").getChildren("multiplayer");
        var total = size(list);
        var mpid = 0;
        var bombcoord = geo.Coord.new();
        bombcoord.set_latlon(lat,lon,0); # Set alt to zero to have a 2D representation
        for(var i = 0; i < total; i += 1) {
            var mplat = getprop("ai/models/multiplayer[" ~ i ~ "]/position/latitude-deg");
            var mplon = getprop("ai/models/multiplayer[" ~ i ~ "]/position/longitude-deg");
            var callsign = getprop("ai/models/multiplayer[" ~ i ~ "]/callsign");
            if (callsign != except) {
                var mpcoord = geo.Coord.new();
                mpcoord.set_latlon(mplat,mplon,0);
                var distm = bombcoord.direct_distance_to(mpcoord);
                var distnm = distm * M2NM;
                if (distm < 300) {
                    var msg = notifications.ArmamentNotification.new("mhit", 4, damage.DamageRecipient.typeID2emesaryID(typeID));
                    msg.RelativeAltitude = alt;
                    msg.Bearing = 90;
                    msg.Distance = distm;  # this has been buging alot. so if it hits itll hit good. if not then no hit good
                    msg.RemoteCallsign = callsign;
                    #notifications.hitBridgedTransmitter.NotifyAll(msg);
                    hitqueue.append(msg);
                    # TODO: add callsign detection, done
                    print("That bombs explosion effected other targets:");
                    print(callsign);
                    damage.damageLog.push(sprintf("Explosion of the previous weapon hit "~callsign~" at %.1f meters", distm));
                }
            }
        }
	},

    # OPRF missile-code.nas EnergyBleed
    energyBleed: func (gForce, altitude) {
        if (me.haswings == 1) gForce = 0;
        # Bleed of energy from pulling Gs.
        # This is very inaccurate, but better than nothing.
        #
        # First we get the speedloss due to normal drag:
        me.b300 = me.bleed32800at0g();
        me.b000 = me.bleed0at0g();
        #
        # We then subtract the normal drag from the loss due to G and normal drag.
        me.b325 = me.bleed32800at25g()-me.b300;
        me.b025 = me.bleed0at25g()-me.b000;
        me.b300 = 0;
        me.b000 = 0;
        #
        # We now find what the speedloss will be at sealevel and 32800 ft.
        me.speedLoss32800 = me.b300 + ((gForce-0)/(25-0))*(me.b325 - me.b300);
        me.speedLoss0 = me.b000 + ((gForce-0)/(25-0))*(me.b025 - me.b000);
        #
        # We then inter/extra-polate that to the currect density-altitude.
        me.speedLoss = me.speedLoss0 + ((altitude-0)/(32800-0))*(me.speedLoss32800-me.speedLoss0);
        #
        # For good measure the result is clamped to below zero.
        me.speedLoss = math.min(me.speedLoss, 0);
        me.energyBleedKt += me.speedLoss * FPS2KT;
        me.speedLoss = me.speedLoss*(me.f_lbs>0 and me.vector_thrust?0.333:1);# vector thrust will only bleed 1/3 of the calculated loss.
        #me.steer_for_free = 0;
        print("SPEEDLOSS: ",me.speedLoss);
        print("SPEEDLOKT: ",me.energyBleedKt);
        return me.speedLoss;
    },

    bleed32800at0g: func () {
        me.loss_mps = 0 + ((me.last_dt - 0)/(15 - 0))*(-330 - 0);
        return me.loss_mps*M2FT;
    },

    bleed32800at25g: func () {
        me.loss_mps = 0 + ((me.last_dt - 0)/(3.5 - 0))*(-240 - 0);
        return me.loss_mps*M2FT;
    },

    bleed0at0g: func () {
        me.loss_mps = 0 + ((me.last_dt - 0)/(22 - 0))*(-950 - 0);
        return me.loss_mps*M2FT;
    },

    bleed0at25g: func () {
        me.loss_mps = 0 + ((me.last_dt - 0)/(7 - 0))*(-750 - 0);
        return me.loss_mps*M2FT;
    },

    update: func(){
        # calculate life time of the missile
        var dt = getprop("sim/time/delta-sec");
        var init_launch = 0;
        if(me.life_time > 0)
        {
            init_launch = 1;
        }
        me.life_time += dt;
        # record coords so we can give the latest nearest position for impact.
        me.last_coord = geo.Coord.new().set_latlon(me.coord.lat(), me.coord.lon(), me.coord.alt());
        
        # calculate speed vector before steering corrections.
        # Cut rocket thrust after boost duration.
        # Also cut rocket when misile is "dropped", and ignitie it after the custom delay
        var f_lbs = me.force_lbs;
        if(getprop("controls/armament/missile/rail") == 1){
            if (debugsysmessages == 1) {
                print("Missile launched from a rail");
            }
            f_lbs = me.force_lbs * 0.3; # fire the rocket motor
            if(me.life_time > 0)
            {
                f_lbs = me.force_lbs * 0.3;
                var Dapath = me.missile_model; # Engine smoke and flame activated
            if(me.model.getNode("path", 1).getValue() != Dapath)
                {
                #print(Dapath);
                    me.reload_model(Dapath);
                }
            }
            if(me.life_time > me.ignitedelay)
            {
                f_lbs = me.force_lbs * 0.3;
            }
        } else{ # No rail
            if (debugmessages == 1) {
                print("Missile ejected from a hardpoint!");
            }
            var Dapath = me.missile_model; # Engine delay start
            if(me.model.getNode("path", 1).getValue() != Dapath)
            {
            #print(Dapath);
                me.reload_model(Dapath);
            }
            f_lbs = 0;
            if(me.life_time > 0)
            {
                f_lbs = me.force_lbs * 0;
            }
            if(me.life_time > me.ignitedelay)
            {
                if (debugsysmessages == 1) {
                    print("Ignititon delay over. Starting engine...");
                }
                f_lbs = me.force_lbs * 0.3;
                #var Dapath = me.missile_model;
                #if(me.model.getNode("path", 1).getValue() != Dapath) {
                #    me.reload_model(Dapath);
                #}
            }
        }
        if(me.life_time > me.thrust_duration)
        {
            f_lbs = me.force_lbs_stage2 * 0.3;
            if (debugflight == 1) {
                print("Engine stage2 active");
            }
        }
        # Rocket stage 2
        if (me.life_time > me.thrust_duration + me.thrust_duration_stage2) # Adding them fixes the stage 2 bug
        {
            #var Dapath = me.missile_NoSmoke;
            #if(me.model.getNode("path", 1).getValue() != Dapath)
            #{
            #    #print(Dapath);
            #    me.reload_model(Dapath);
            #}
            #print( me.model.getNode("path", 1).getValue());
            f_lbs = 0;
            if (debugsysmessages == 1) {
                print("Ran out of fuel in both stages!");
            }
            #me.smoke_prop.setBoolValue(0);
        }
        me.f_lbs = f_lbs;
            if (debugflight == 1) {
            print("Engine thrust:", f_lbs);
            }
            # Anti-Rad | Broken
            if(me.fox == "Magnum") {
                print("Anti-Rad: Checking");
                if ( getprop("payload/armament/spike") == 0 ) {
                    print("Anti-Rad Missile Lost track because the target stopped locking on us!");
            #me.animate_explosion();
                    me.reset_steering();
                    me.free = 1;
                }
            }


        if(me.life_time > me.Life) # life cap
        {
            me.free = 1;
            return me.del();
        }
        # get total speed.
        var d_east_ft  = me.s_east * dt;
        var d_north_ft = me.s_north * dt;
        var d_down_ft  = me.s_down * dt;
        var pitch_deg  = me.pitch;
        var hdg_deg    = me.hdg;
        var dist_h_ft  = math.sqrt((d_east_ft * d_east_ft) + (d_north_ft * d_north_ft));
        var total_s_ft = math.sqrt((dist_h_ft * dist_h_ft) + (d_down_ft * d_down_ft));
        
        # get air density and speed of sound (fps):
        var alt_ft = me.altN.getValue();
        var rs = me.rho_sndspeed(alt_ft);
        var rho = rs[0];
        var sound_fps = rs[1];
        
        # Adjust Cd by Mach number. The equations are based on curves
        # for a conventional shell/bullet (no boat-tail).
        var cdm = 0;
        var speed_m = (total_s_ft / dt) / sound_fps;
        me.speed_mach = speed_m;
        if (debugflight == 1) {
            print("Speed (mach):");
            print(speed_m);
        }

        if(speed_m < 0.7)
        {
            cdm = 0.0125 * speed_m + me.cd;
        }
        elsif(speed_m < 1.2)
        {
            cdm = 0.3742 * math.pow(speed_m, 2) - 0.252 * speed_m + 0.0021 + me.cd;
        }
        else
        {
            cdm = 0.2965 * math.pow(speed_m, -1.1506) + me.cd;
        }

        # Self distruction
        if (me.armsd == 0) {
            if (speed_m > me.SDspeed) {
                # arm sd
                me.armsd = 1;
            }
        }
        
        if(me.armsd == 1) {
            if(speed_m < me.SDspeed){
                if (debugflight == 1) {
                    print("missile is slower then the SDSPEED (in mach)");
                }
                me.free = 1;
                setprop("payload/armament/flares", 0);
                me.animate_explosion();
                settimer(func(){ me.del(); }, 1);
                setprop("sim/messages/atc", "Missile self distructed. (too low speed)");
                return;
            }
        }


        # add drag to the total speed using Standard Atmosphere
        # (15C sealevel temperature);
        # rho is adjusted for altitude in environment.rho_sndspeed(altitude),
        # Acceleration = thrust/mass - drag/mass;
        var mass = me.weight_launch_lbs / slugs_to_lbs;
        var old_speed_fps = total_s_ft / dt;
        var acc = f_lbs / mass;
        # add energy bleed here
        var drag_acc = (cdm * 0.5 * rho * old_speed_fps * old_speed_fps * me.eda / mass);
        var gspeedfps = me.energyBleed(me.GLOAD, me.altN.getValue() + me.density_alt_diff); # This is a negitive number
        #screen.log.write("GLOAD");
        #screen.log.write(me.GLOAD);
        # here is a limit for not "Go over" the theoric max speed of the missile
        if(speed_m > me.maxSpeed)
        {
            var speed_fps = old_speed_fps - drag_acc + gspeedfps;
        }
        else
        {   
            if (gspeedfps < -10) {
                var speed_fps = old_speed_fps - drag_acc + gspeedfps + acc;
            } else {
                var speed_fps = old_speed_fps - drag_acc + gspeedfps + acc;
            }
        }
        print("acc: ", acc, " _drag_acc: ", drag_acc, " energybleedfps: ", gspeedfps);
        
        # break down total speed to North, East and Down components.
        var speed_down_fps = math.sin(pitch_deg * D2R) * speed_fps;
        var speed_horizontal_fps = math.cos(pitch_deg * D2R) * speed_fps;
        var speed_north_fps = math.cos(hdg_deg * D2R) * speed_horizontal_fps;
        var speed_east_fps = math.sin(hdg_deg * D2R) * speed_horizontal_fps;
        
        # add gravity to the vertical speed (no ground interaction yet).
        speed_down_fps -= 32.1740485564 * dt;
        
        # calculate altitude and elevation velocity vector (no incidence here).
        var alt_ft = me.altN.getValue() + (speed_down_fps * dt);
        pitch_deg = math.atan2(speed_down_fps, speed_horizontal_fps) * R2D;
        if (me.eject != 1) {
            me.pitch = pitch_deg;
        } else {
            print("ejection pitch");
            me.pitch = -90;
        }

        
        var dist_h_m = speed_horizontal_fps * dt * FT2M;
        
        # Guidance
        if(me.status == 2 and me.free == 0)
        {
            if(me.life_time > me.ignitedelay)
            {
                me.update_track();
                if (debugflight == 1) {
                    print("!GUIDEANCE UPADATE!");
                }
            }
            if (debugflight == 1) {
                print("Life time:");
                print(me.life_time);
            }

        
            if(init_launch == 0 )
            {
                # use the rail or a/c pitch for the first frame.
                # aero dynamics / engine deg
                if (me.eject != 1) {
                    if (me.isbomb == 1) {
                        pitch_deg = getprop("orientation/pitch-deg") - 3.5;
                    } elsif (me.ignitedelay != 0) {
                        # drop missile
                        if (me.rail != 0) {
                            pitch_deg = getprop("orientation/pitch-deg") - 2.8;
                        } else {
                            pitch_deg = getprop("orientation/pitch-deg");
                        }
                        
                    } else {
                        # railed
                        pitch_deg = getprop("orientation/pitch-deg");

                    }
                } else {
                    pitch_deg = 90; # eject!
                }
            } 
            else
            {
                # here will be set the max angle of pitch and the max angle
                # of heading to avoid G overload
                var myG = steering_speed_G(me.track_signal_e, me.track_signal_h, (total_s_ft / dt), mass, dt);
                if(me.max_g < myG)
                {
                    var MyCoef = max_G_Rotation(me.track_signal_e, me.track_signal_h, total_s_ft, mass, 1, me.max_g);
                    me.track_signal_e = me.track_signal_e * MyCoef;
                    me.track_signal_h = me.track_signal_h * MyCoef;
                    myG = steering_speed_G(me.track_signal_e, me.track_signal_h, (total_s_ft / dt), mass, dt);
                }
                me.GLOAD = myG;
                pitch_deg += me.track_signal_e;
                hdg_deg += me.track_signal_h;

                me.checkflares();
                #check for flares!


                var OurAlt = props.globals.getNode("position/altitude-ft");
                var OurLat = props.globals.getNode("position/latitude-deg");
                var OurLon = props.globals.getNode("position/longitude-deg");
                    if (debugflight == 1) {
                        print("MSL Still Tracking Target : Elevation ", me.track_signal_e, "Heading ", me.track_signal_h, " Gload : ", myG);
                    }
                    me.checkflares();
                    }
                }
                if (debugflight == 1) {
                    print("Missile Main Status: ", me.status, " Is the missile delocked? ", me.free, " Is the missile fired? : ", init_launch);
                    print("**Altitude : ", alt_ft, " NextGroundElevation : ", me.nextGroundElevation, "Heading : ", hdg_deg, " **Pitch : ", pitch_deg, " dt :", dt);
                }



        # get horizontal distance and set position and orientation.
        var dist_h_m = speed_horizontal_fps * dt * FT2M;
        me.coord.apply_course_distance(hdg_deg, dist_h_m);
        me.latN.setDoubleValue(me.coord.lat());
        me.lonN.setDoubleValue(me.coord.lon());
        me.altN.setDoubleValue(alt_ft);
        me.coord.set_alt(alt_ft);
        if (me.eject != 1) {
            me.pitchN.setDoubleValue(pitch_deg);
        } else {
            print("Pitch set!");
            me.pitchN.setDoubleValue(-90); # straight down
        }

        me.hdgN.setDoubleValue(hdg_deg);
        # for missile view camera
        # missile cam
        # msl cam
        # camera
        # view
        setprop("controls/armament/pos/lat",me.coord.lat());
        setprop("controls/armament/pos/lon",me.coord.lon());
        setprop("controls/armament/pos/alt",alt_ft);
        setprop("controls/armament/pos/hdg",hdg_deg);
        if (me.eject == 1 or getprop("f22/mslv") == 1) {
            # ejection!!
            setprop("f22/ejection/lat",me.coord.lat());
            setprop("f22/ejection/lon",me.coord.lon());
            setprop("f22/ejection/alt",alt_ft);
        }

        me.sendinflight(1,me.coord.lat(),me.coord.lon(),alt_ft,hdg_deg,me.pitch,me.speed_mach,me.unique_id,0,0); # For damage: Send missile smoke over air


        # Velocities Set
        me.trueAirspeedKt.setValue(speed_m*661); #Coz the speed is in mach
        me.verticalSpeedFps.setValue(speed_down_fps);
        
        # this is for ground detection fr A/G cruise missile
        # IMPROVE
        if(alt_ft < 1000)
        {
            var geoPlus2 = nextGeoloc(me.coord.lat(), me.coord.lon(), me.hdg, total_s_ft * FT2M, 2);
            me.nextGroundElevation = geo.elevation(geoPlus2.lat(), geoPlus2.lon());
        }
        
        # Proximity detection
        
        if(me.status == 2)
        {
            var v = me.poximity_detection();
            if(! v and me.cmsfool == 0) # exploded
            {
                # we exploded, but need a few more secs to spawn
                # the explosion animation.
                settimer(func{me.del();}, 4);
                    if (debugmessages == 1) {
                        print("booom he ded like a brick xd (missile hit target successfully!)");
                    }
                    setprop("payload/armament/flares", 0);
                    # Delete the missile over damage
                    #sendinflight: func(call,lat,lon,alt,hdg,ptch,speed,unique,deleted,tid){
                    var typeID = 0;
                    typeID = me.getTypeID(me.NameOfMissile);
                        if(me.NameOfMissile == "Aim-260"){me.NameOfMissile="Aim-260";typeID = 53;}
                        if(me.NameOfMissile == "Aim-120"){me.NameOfMissile="Aim-120";typeID = 52;}
                        if(me.NameOfMissile == "Aim-7"){me.NameOfMissile="Aim-7";typeID = 55;}
                        if(me.NameOfMissile == "Aim-9x"){me.NameOfMissile="Aim-9x";typeID = 98;}
                        if(me.NameOfMissile == "GBU-39"){me.NameOfMissile="GBU-39";typeID = 35;}  # Missile definitions   
                        if(me.NameOfMissile == "JDAM"){me.NameOfMissile="JDAM";typeID = 35;}  
                        if(me.NameOfMissile == "Aim-9m"){me.NameOfMissile="Aim-9m";typeID = 69;}  
                        if(me.NameOfMissile == "XMAA"){me.NameOfMissile="XMAA";typeID = 59;}  # Aim-132 This XMAA is tempory. testing a longrange BVR missile Can only be accessed if the callsign is the developers callsign. AKA: me :D
                        if(me.NameOfMissile == "AGM-154"){me.NameOfMissile="AGM-154";typeID = 4;}
                        if(me.NameOfMissile == "AGM-84"){me.NameOfMissile="AGM-84";typeID = 1;}         
                        if(me.NameOfMissile == "AGM-88"){me.NameOfMissile="AGM-88";typeID = 2;}    
                        if(me.NameOfMissile == "AGM-65"){me.NameOfMissile="AGM-65";typeID = 58;}
                        if(me.NameOfMissile == "TB-01"){me.NameOfMissile="TB-01";typeID = 35;}
                        if(me.NameOfMissile == "eject"){me.NameOfMissile="eject";typeID = 93;}
                    me.sendinflight(0,0,0,0,0,0,0,me.unique_id,1,typeID);
                    # are we a bomb?
                    if (me.isbomb == 1) {
		       	        var static = geo.put_model(getprop("payload/armament/models") ~ "crater_big.xml", me.coord.lat(), me.coord.lon());
		       	        if(getprop("payload/armament/msg")) {
                            #sendCrater: func (lat,lon,alt,size,hdg,static) 
                            me.sendCrater(me.coord.lat(), me.coord.lon(), me.coord.alt(), 1, 0, static, typeID, me.Tgt.get_Callsign()); # Hit everything EXCEPT the target we just hit dead on
                            if (getprop("f22/debug")) {
                                screen.log.write("Bomb exploded!",0,1,0);
                            }
				        }
                    }
                return;
            }
            if(me.life_time > me.ignitedelay)
            {
                # if not exploded, check if the missile can keep the lock
                if(me.free == 0)
                {
                    var g = steering_speed_G(me.track_signal_e, me.track_signal_h, (total_s_ft / dt), mass, dt);
                    if(g > me.max_g)
                    {
                        me.free = 1;
                        setprop("payload/armament/flares", 0);
                        print("Too much G in missile to hit the target");
                    }
                }
            }
            
            # ground interaction
            var ground = geo.elevation(me.coord.lat(), me.coord.lon());
            #print("Ground :", ground);
            if(ground != nil)
            {
                if(ground > alt_ft*FT2M)
                {
                    if (me.isbomb == 1){
                        var info = geodinfo(me.coord.lat,me.coord.lon);
                        var static = "ae";
                        if (info == nil) {
		                	print("Nil, Regular ground");
                                var static = geo.put_model(getprop("payload/armament/models") ~ "crater_big.xml", me.coord.lat(), me.coord.lon());
                                #me.sendCrater(me.coord.lat(), me.coord.lon(), me.coord.alt(), 1, 0, static, me.getTypeID(me.NameOfMissile)); # Hit everything INCLUDING our target that we missed (if not far away)  } elsif (info[1] == nil) {
		                	print("Building go bye bye!!");
                            var static = geo.put_model(getprop("payload/armament/models") ~ "crater_big.xml", me.coord.lat(), me.coord.lon());
		                } elsif (!info[1].solid) {
		                 	print("Splash!");
                            var static = "ae";
		                } else {
		                	print("Regular ground");
                            var static = geo.put_model(getprop("payload/armament/models") ~ "crater_big.xml", me.coord.lat(), me.coord.lon());
		                }
                        if (static != "ae") {
		       	            if(getprop("payload/armament/msg")) {
                                    #sendCrater: func (lat,lon,alt,size,hdg,static)
                                var static = geo.put_model(getprop("payload/armament/models") ~ "crater_big.xml", me.coord.lat(), me.coord.lon());
                                me.sendCrater(me.coord.lat(), me.coord.lon(), me.coord.alt(), 1, 0, static, me.getTypeID(me.NameOfMissile)); # Hit everything INCLUDING our target that we missed (if not far away) 
				            }
                        }
                    }
                    if (debugflight == 1) {
                        print("Missile hit the ground");
                    }
                    me.free = 1;
                    setprop("payload/armament/flares", 0);
                    me.animate_explosion();
                    settimer(func(){ me.del(); }, 5);
                    return;
                }
            }
        }
        # record the velocities for the next loop.
        me.s_north = speed_north_fps;
        me.s_east = speed_east_fps;
        me.s_down = speed_down_fps;
        me.total_speed_ft = total_s_ft;
        me.alt = alt_ft;
        me.pitch = pitch_deg;
        me.hdg = hdg_deg;
        if(me.life_time < me.Life)
        {
            settimer(func(){ me.update()}, 0);
        }
        me.last_dt = dt;
    },


    update_track: func()
    {
    if (me.fox == "Fox 3" and me.pitbull == 1 and me.Tgt != nil) {
        # Check notch
        var bandit = me.Tgt.get_Callsign();
        var targetmpid = misc.smallsearch(bandit); # replace with this
        var targetheading = getprop("ai/models/multiplayer[" ~ targetmpid ~ "]/orientation/true-heading-deg");
        var notched = math.abs(radar.filtercheck(me.hdg, targetheading));
        me.notched = notched;
        print("======NOTCH VAR:======");
        print(notched);
    }

        # Notching
        if (me.notched < 0.35 and me.gpstarget == 0 and me.fox == "Fox 3" and me.losttrack == 0 and me.old_chaff != 0) {
            # bandit trying to notch us
            #screen.log.write("The missile was delocked with a notch");
            me.losttrack = 1;
        }
        if (me.losttrack == 1 and me.notched > 0.5 and me.reacquire == 1) {
            # Re-acquire
            #screen.log.write("searching to relock on the target");
            var enemy = geo.Coord.new();
            enemy.set_latlon(me.Tgt.get_Latitude(),me.Tgt.get_Longitude(),me.Tgt.get_altitude());
            var mslfov = me.missile_fov;
            var thebearing = me.coord.course_to(enemy);
            # FOV Check!
            print("");
            print("==================Searching... to reqac!===================");
            print("me.hdg");
            print(me.hdg);
            print("thebearing");
            print(thebearing);
            print("");
            if (me.hdg + mslfov > thebearing and me.hdg - mslfov < thebearing) {
                # Missile re-locked
                me.losttrack = 0;
            }
        }
        if(me.Tgt == nil) {
            me.fox = "Fox 1";                
            setprop("payload/armament/flares", 0);
            print("tgt nil");
            if (me.gpstarget == 0) {
                me.free = 1;
                return(1);
            }
        }
        if(me.status == 0)
        {
            # Status = searching.
            #me.reset_seeker();
            #SwSoundVol.setValue(vol_search);
            #settimer(func(){ me.search()}, 0.1);
            return(1);
        }
        elsif(me.status == -1)
        {
            # Status = stand-by.
            #me.reset_seeker();
            #SwSoundVol.setValue(0);
            return(1);
        }
        #if(! me.Tgt.Valid.getValue())
        #{
        #    # Lost of lock due to target disapearing:
        #    return to search mode.
        #    me.status = 0;
        #    me.reset_seeker();
        #    SwSoundVol.setValue(vol_search);
        #    settimer(func me.search(), 0.1);
        #    return(1);
        #}
        
        # time interval since lock time or last track loop.
        var time = props.globals.getNode("/sim/time/elapsed-sec", 1).getValue();
        var dt = time - me.update_track_time;
        me.update_track_time = time;
        var last_tgt_e = me.curr_tgt_e;
        var last_tgt_h = me.curr_tgt_h;
        if(me.status == 1)
        {
            # status = locked : get target position relative to our aircraft.
            me.curr_tgt_e = me.Tgt.get_total_elevation(OurPitch.getValue());
            me.curr_tgt_h = me.Tgt.get_deviation(OurHdg.getValue(), geo.aircraft_position());
        }
        else
        {
            # status = launched : compute target position relative to seeker head.
            # Get target position.
    if (me.gpstarget == 1){
    var lat = me.gpslat;
    var lon = me.gpslon;
    var alt = me.gpsalt;
    print(lat);
    print(lon);
    var coord = geo.Coord.new();
    var gndelev = alt*FT2M;
    if (gndelev <= 0) {
        gndelev = geo.elevation(lat, lon);
       if (gndelev != nil){
            print("gndelev: " ~ gndelev);
        }
       if (gndelev == nil){
            # oh no
            gndelev = 0;
        }
    }
    print(gndelev);
    var t_alt =  gndelev;
    } else {
        if (me.Tgt == nil) {
            me.free = 1;
            return;
        }
    var t_alt =  me.Tgt.get_altitude();
    }

            
            # problem here : We have to calculate de alt difference before
            # calculate the other coord.
            # Prevision of the next position with speed & heading and dt->time to next position
            # Prevision of the next altitude depend on the target appproch on the next second. dt = 0.1
            #me.vApproch;
                        if (me.gpstarget == 1){
                        var next_alt = t_alt;
                        } else {
                            if (me.Tgt == nil) {
                                return;
                            }
                     var next_alt = t_alt - math.sin(me.Tgt.get_Pitch() * D2R) * me.Tgt.get_Speed() * 0.5144 * 0.1;
                        }

            
            # nextGeo, depending of the new alt, with a constant speed of the
            # aircraft, 0.2 is the "time"of the precision, in second. This need
            # to be not arbitrary
            
    if (me.gpstarget == 1) {
   #var lat = getprop("controls/radar/gpslock/lat");
   #var lon = getprop("controls/radar/gpslock/lon");
   #var alt = getprop("controls/radar/gpslock/alt");
    var lat = me.gpslat;
    var lon = me.gpslon;
    var alt = me.gpsalt;

    var coord = geo.Coord.new();
    var gndelev = alt*FT2M;
    if (gndelev <= 0) {
        gndelev = geo.elevation(lat, lon);
       if (gndelev != nil){
            print("gndelev: " ~ gndelev);
        }
       if (gndelev == nil){
            # oh no
            gndelev = 0;
        }
    }
    print(gndelev);
    
            var nextGeo = nextGeoloc(lat,
                lon,
                0,
                0,
                0.1);
                t_alt = gndelev;
                print("target set to gps");
            } else {
            var nextGeo = nextGeoloc(me.Tgt.get_Latitude(),
            me.Tgt.get_Longitude(),
            me.Tgt.get_heading(),
            me.Tgt.get_Speed() * 0.5144,
            0.1);
            t_alt = next_alt;
            }
            # Done with targeting
            #print("target ran");


            me.t_coord.set_latlon(nextGeo.lat(), nextGeo.lon(), t_alt);
            
            #print("Alt: ", t_alt, " Lat", me.Tgt.get_Latitude(), " Long : ", me.Tgt.get_Longitude());
            
            # Calculate current target elevation and azimut deviation.
            var t_dist_m = me.coord.distance_to(me.t_coord);
            var t_alt_delta_m = (t_alt - me.alt) * FT2M;
            var t_elev_deg = math.atan2(t_alt_delta_m, t_dist_m ) * R2D;
            #print("DeltaElevation ", t_alt_delta_m);
            
            # cruise mode control :
            if(me.cruisealt != 0)
            {
                # this is for Air to ground cruise missile (SCALP, Taurus,
                # Tomahawk...)
                if(me.cruisealt < 10000)
                {
                    var Daground = 0;
                    if(me.fox == "A/G")
                    {
                        Daground = me.nextGroundElevation; #in meters
                    }
                    if(t_dist_m > 5000)
                    {
                        # it's 1 or 2 seconds for this kinds of missiles...
                        var t_alt_delta_m = (me.cruisealt + Daground - me.alt) * FT2M;
                        if(me.cruisealt + Daground > me.alt)
                        {
                            # 200 is for a very short reaction to terrain
                            var t_elev_deg = math.atan2(t_alt_delta_m, 200) * R2D;
                        }
                        else
                        {
                            # that means a dive angle of 22.5° (a bit less 
                            # coz me.alt is in feet) (I let this alt in feet on purpose (more this figure is low, more the future pitch is high)
                            var t_elev_deg = math.atan2(t_alt_delta_m, me.alt) * R2D;
                        }
                    }
                    else
                    {
                        # we put 9 feets up the target to avoid ground at the
                        # last minute...
                        var t_elev_deg = math.atan2(t_alt_delta_m + 3, t_dist_m) * R2D;
                    }
                }
                else
                {
                    # other kind of cruise missile like AIM54, perhaps METEOR ?
                    if(me.diveToken == 0)
                    {
                        # first, get cruise altitude. at mach 5, 20km is done in
                        # 10 seconds...
                        var t_alt_delta_m = (me.cruisealt - me.alt) * FT2M;
                        var t_elev_deg = math.atan2(t_alt_delta_m, t_alt_delta_m * 2) * R2D;
                        if (me.pitbullrngm != 0) {
                            if(me.pitbull == 1) 
                            {
                                # old logic: me.cruisealt - me.alt < 100
                                me.diveToken = 1;
                            }
                        } else {
                            if(me.cruisealt - me.alt < 100) 
                            {
                                # old logic: 
                                me.diveToken = 1;
                            }
                        }
                        #print("Direct distance", me.coord.direct_distance_to(me.t_coord), " t_dist_m", t_dist_m);
                    }
                }
            }
            
            me.curr_tgt_e = t_elev_deg - me.pitch;
            
            #print(me.curr_tgt_e);
            
            var t_course = me.coord.course_to(me.t_coord);
            me.curr_tgt_h = t_course - me.hdg;
            
            var modulo180 = math.mod(me.curr_tgt_h, 360);
            if(modulo180 > 180)
            {
                modulo180 = -(360 - modulo180);
            }
            if(modulo180 < -180)
            {
                modulo180 = (360 - modulo180);
            }
            
            # here is how to calculate the own missile detection limitation
            if((math.abs(me.curr_tgt_e) > me.missile_fov)
                or (math.abs(modulo180) > me.missile_fov))
            {
            if (debugflight == 1) {
                print("me.missile_fov:", me.missile_fov, "me.curr_tgt_e:", me.curr_tgt_e, "degree h me.curr_tgt_h:", me.curr_tgt_h, "t_course:", t_course, "me.hdg:", me.hdg, "modulo180:", modulo180);
            }
                me.free = 1;
                setprop("payload/armament/flares", 0);
            }
            #print("Target Elevation(ft): ", t_alt, " Missile Elevation(ft):", me.alt, " Delta(meters):", t_alt_delta_m);
            # The t_course is false. Prevision is false
            #print("The Target is at: ", t_course, " MyCourse: ", me.hdg, " Delta(degrees): ", me.curr_tgt_h );
            #print("me.curr_tgt_e", me.curr_tgt_e);
            
            # compute gain to reduce target deviation to match an optimum 3 deg
            # this augments steering by an additional 10 deg per second during
            # the trajectory first 2 seconds.
            # then, keep track of deviations at the end of these two initial
            # 2 seconds.
            var e_gain = 1;
            var h_gain = 1;
            if(me.rail == "true" or me.life_time > 2)
            {
                if(me.life_time < 3)
                {
                    if(me.curr_tgt_e > 3 or me.curr_tgt_e < -3)
                    {
                        e_gain = 1 + (0.1 * dt);
                    }
                }
                if(me.curr_tgt_h > 3 or me.curr_tgt_h < -3)
                {
                    h_gain = 1 + (0.1 * dt);
                }


            }
            me.init_tgt_e = 0; #last_tgt_e;
            me.init_tgt_h = 0; #last_tgt_h;
            if (me.pitbullrngm != 0) {

                print("can pitbull");
                # can pitbull
                if (1 == 1) {
                    if (t_dist_m > me.pitbullrngm + 30000) { # 16nm

                        # Cruise
                        if (me.coord.alt() > me.cruisealt - 1000 and me.coord.alt() < me.cruisealt + 1000) {
                            e_gain = 1;
                        } else {
                            e_gain = 0.001;
                        }
                        e_gain = 0.01;
                        h_gain = 0.01;
                    } elsif (t_dist_m > me.pitbullrngm + 20000) { # 10nm
                                # Cruise
                            if (me.coord.alt() > me.cruisealt - 1000 and me.coord.alt() < me.cruisealt + 1000) {
                                e_gain = 1;
                            } else {
                                e_gain = 0.05;
                            }
                            h_gain = 0.05;
                        }  elsif (t_dist_m > me.pitbullrngm + 10000) { # 10nm
                        if (me.coord.alt() > me.cruisealt - 1000 and me.coord.alt() < me.cruisealt + 1000) {
                            e_gain = 1;
                        } else {
                            e_gain = 0.1;
                        }
                            h_gain = 0.1;

                            #missilealert();
                        }  elsif (t_dist_m > me.pitbullrngm + 5000) { # 10nm
                        if (me.coord.alt() > me.cruisealt - 3000 and me.coord.alt() < me.cruisealt + 3000) {
                            e_gain = 1;
                        } else {
                            e_gain = 0.2;
                        }
                            h_gain = 0.2;
                            #missilealert();
                        }  elsif (t_dist_m > me.pitbullrngm) { # 10nm
                            e_gain = (me.update_track_time-me.StartTime - 1) / 4;
                            h_gain = (me.update_track_time-me.StartTime - 1) / 4;
                            me.pitbull = 1;
                            #missilealert();
                        }


                        if (me.pitbull == 1) {
                            #screen.log.write("PB");
                        if (me.losttrack != 1) {
                            e_gain = 1;
                            h_gain = 1;
                        } else {
                            #screen.log.write("Gains lowered");
                            e_gain = 0.01;
                            h_gain = 0.01;
                        }

                        }

                    }
                }
            if(me.update_track_time - me.StartTime < me.ignitedelay+0.5)
            {
                 if (me.pitbullrngm == 0) {
                  #  screen.log.write("pitbull is appearntly off");
                e_gain = (me.update_track_time-me.StartTime - 1) / 8;
                h_gain = (me.update_track_time-me.StartTime - 1) / 8;
                 }
               
                #e_gain = 0;
                #h_gain = 0;

            }
            #if(me.update_track_time - me.StartTime < me.ignitedelay+0.5)
            #{
            #    e_gain = 0;
            #    h_gain = 0;
            #}
            #screen.log.write(e_gain);
            print((me.update_track_time-me.StartTime-1)/2);
            # compute target deviation variation then seeker move to keep
            # this deviation constant.
            # Main Guidance Coeff:
            
            me.track_signal_e = (me.curr_tgt_e - me.init_tgt_e) * e_gain;
            me.track_signal_h = (me.curr_tgt_h - me.init_tgt_h) * h_gain;
            
            #print(" me.track_signal_e = ", me.track_signal_e, " me.track_signal_h = ", me.track_signal_h);
            #print ("**** curr_tgt_e = ", me.curr_tgt_e, " curr_tgt_h = ", me.curr_tgt_h, " me.track_signal_e = ", me.track_signal_e, " me.track_signal_h = ", me.track_signal_h);
        }
        
        # compute HUD reticle position.
        
        if(me.status == 1)
        {
            var h_rad = (90 - me.curr_tgt_h) * D2R;
            var e_rad = (90 - me.curr_tgt_e) * D2R;
            #var devs = f14_hud.develev_to_devroll(h_rad, e_rad);
            #var combined_dev_deg = devs[0];
            #var combined_dev_length =  devs[1];
            #var clamped = devs[2];
            #if(clamped)
            #{
            #    SW_reticle_Blinker.blink();
            #}
            #else
            #{
            #    SW_reticle_Blinker.cont();
            #}
            #HudReticleDeg.setValue(combined_dev_deg);
            #HudReticleDev.setValue(combined_dev_length);
        }
        if(me.status != 2 and me.status != -1)
        {
            me.check_t_in_fov();
            # we are not launched yet: update_track() loops by itself at 10 Hz.
            #SwSoundVol.setValue(vol_track);
        }
        if(me.status == 2 and me.free == 0 and me.life_time > me.Life)
        {
            settimer(func(){ me.update_track(); }, 0.1);
        }
        return(1);
    },

    
    poximity_detection: func() {
        if (me.eject == 1) {
            return 1;
        }
        var semiactive = 0;
        var target = radar.GetTarget();
# If there is no target. Print. "there is no target"; to allow for shooting missiles at no targets. For ejecting etc.
        if( me.fox == "Fox 1" )   {
            semiactive = 1;

            if(target == nil) { # or me.   ? forgot what my idea was here
                if (debugsysmessages == 1) {
                   print("poximity_detection(): There is no target! Not going to hit anyone");
                }
                return(1); # Missile searching
            }
        }
        if ( me.fox != "Fox 4" or me.fox != "ejecting" and me.eject != 1) { # ejecting only Fox 4 dosent exist
        if (debugsysmessages == 1) {
            print("poximity_detection(): Fox isnt 1 so Tgt exists: Checking if we hit");    
        }
        me.t_coord.set_latlon(me.Tgt.get_Latitude(), me.Tgt.get_Longitude(), me.Tgt.get_altitude());
        var cur_dir_dist_m = me.coord.direct_distance_to(me.t_coord);
        var BC = cur_dir_dist_m;
        var AC = me.direct_dist_m;
        if(me.last_coord != nil)
        {
            var AB = me.last_coord.direct_distance_to(me.coord);
        }
        # 
        #  A_______C'______ B
        #   \      |      /     We have a system  :   x²   = CB² - C'B²
        #    \     |     /                            C'B  = AB  - AC'
        #     \    |x   /                             AC'² = A'C² + x²
        #      \   |   /
        #       \  |  /        Then, if I made no mistake : x² = BC² - ((BC²-AC²+AB²)/(2AB))²
        #        \ | /
        #         \|/
        #          C
        # C is the target. A is the last missile positioin and B tha actual. 
        # For very high speed (more than 1000 m /seconds) we need to know if,
        # between the position A and the position B, the distance x to the 
        # target is enough short to proxiimity detection.
        
        # get current direct distance.
        #print("me.direct_dist_m = ", me.direct_dist_m);
        
        if(me.direct_dist_m != nil)
        {
            var x2 = BC * BC - (((BC * BC - AC * AC + AB * AB) / (2 * AB)) * ((BC * BC - AC * AC + AB * AB) / (2 * AB)));
            if(BC * BC - x2 < AB * AB)
            {
                # this is to check if AC' < AB
                if(x2 > 0)
                {
                    cur_dir_dist_m = math.sqrt(x2);
                }
                #print(" Dist=", y3, "AC =", AC, " AB=", AB, " BC=", BC);
            }
            #print(me.last_coord.alt());
                    if (debugflight == 1) {
-            print("cur_dir_dist_m = ", cur_dir_dist_m, " Distance to target = ", me.direct_dist_m);
    }

            
            if(me.tpsApproch == 0)
            {
                me.tpsApproch = props.globals.getNode("/sim/time/elapsed-sec", 1).getValue();
            }
            else
            {
                me.vApproch = (me.direct_dist_m-cur_dir_dist_m) / (props.globals.getNode("/sim/time/elapsed-sec", 1).getValue() - me.tpsApproch);
                me.tpsApproch = props.globals.getNode("/sim/time/elapsed-sec", 1).getValue();
                #print(me.vApproch);
            }
            
            if(cur_dir_dist_m > me.direct_dist_m and me.direct_dist_m < me.maxExplosionRange * 2)
            {
                if(me.direct_dist_m < me.maxExplosionRange)
                {
                    # distance to target increase, trigger explosion.
                    # get missile relative position to the target at last frame.
                    var t_bearing_deg = me.last_t_coord.course_to(me.last_coord);
                    var t_delta_alt_m = me.last_coord.alt() - me.last_t_coord.alt();
                    var new_t_alt_m = me.t_coord.alt() + t_delta_alt_m;
                    var t_dist_m  = math.sqrt(math.abs((me.direct_dist_m * me.direct_dist_m)-(t_delta_alt_m * t_delta_alt_m)));
                    # create impact coords from this previous relative position
                    # applied to target current coord.
                    me.t_coord.apply_course_distance(t_bearing_deg, t_dist_m);
                    me.t_coord.set_alt(new_t_alt_m);
                    var wh_mass = me.weight_whead_lbs / slugs_to_lbs;
        if (debugflight == 1) {
- print("Missile flight complete: me.direct_dist_m = ", me.direct_dist_m, " time ", getprop("sim/time/elapsed-sec"));
    }
                   
                    impact_report(me.t_coord, wh_mass, "missile"); # pos, alt, mass_slug, (speed_mps)
                    
                    
                    var phrase = me.Tgt.get_Callsign() ~ " has been hit by " ~ me.NameOfMissile ~ ". Distance of impact " ~ sprintf( "%01.0f", me.direct_dist_m) ~ " meters";
                    
                    if(getprop("/payload/armament/msg"))
                    {
                       # setprop("/sim/multiplay/chat", phrase);
                        #var typeID = 0;
    			        var typeID = getprop("controls/armament/missile/typeid");
                        # missile defs
                        if(me.NameOfMissile == "Aim-260"){me.NameOfMissile="Aim-260";typeID = 53;}
                        if(me.NameOfMissile == "Aim-120"){me.NameOfMissile="Aim-120";typeID = 52;}
                        if(me.NameOfMissile == "Aim-7"){me.NameOfMissile="Aim-7";typeID = 55;}
                        if(me.NameOfMissile == "Aim-9x"){me.NameOfMissile="Aim-9x";typeID = 98;}
                        if(me.NameOfMissile == "GBU-39"){me.NameOfMissile="GBU-39";typeID = 35;}  # Missile definitions   
                        if(me.NameOfMissile == "JDAM"){me.NameOfMissile="JDAM";typeID = 35;}  
                        if(me.NameOfMissile == "Aim-9m"){me.NameOfMissile="Aim-9m";typeID = 69;}  
                        if(me.NameOfMissile == "XMAA"){me.NameOfMissile="XMAA";typeID = 59;}  # Aim-132 This XMAA is tempory. testing a longrange BVR missile Can only be accessed if the callsign is the developers callsign. AKA: me :D
                        if(me.NameOfMissile == "AGM-84"){me.NameOfMissile="AGM-84";typeID = 1;}  
                        if(me.NameOfMissile == "AGM-154"){me.NameOfMissile="AGM-154";typeID = 4;}       
                        if(me.NameOfMissile == "AGM-88"){me.NameOfMissile="AGM-88";typeID = 2;}    
                        if(me.NameOfMissile == "AGM-65"){me.NameOfMissile="AGM-65";typeID = 58;}
                        if(me.NameOfMissile == "TB-01"){me.NameOfMissile="TB-01";typeID = 35;}
                        if(me.NameOfMissile == "eject"){me.NameOfMissile="eject";typeID = 93;}
                        
                        if (me.missed == 0) {
                            var msg = notifications.ArmamentNotification.new("mhit", 4, damage.DamageRecipient.typeID2emesaryID(typeID));
                            msg.RelativeAltitude = me.t_coord.alt();
                            msg.Bearing = me.coord.course_to(geo.aircraft_position());
                            msg.Distance = 0.1;  # this has been buging alot. so if it hits itll hit good. if not then no hit good
                            msg.RemoteCallsign = me.Tgt.get_Callsign();
                            notifications.hitBridgedTransmitter.NotifyAll(msg); 
                            if (getprop("f22/debug")) {
                                screen.log.write("Target hit!",0,1,0);
                            }
                            damage.damageLog.push(sprintf("You hit "~me.Tgt.get_Callsign()~" with "~me.NameOfMissile~" at %.1f meters", me.direct_dist_m));
                       
                        } else {
                            screen.log.write("Missile exploded on flare",1,0,0);
                            settimer(func(){ me.del(); }, 1);
                        }
                         var missilename = "invalid weapon";
                        if (getprop("payload/armament/oldmsg") == 1){
                            if (me.NameOfMissile == "Aim-9x"){
                                missilename = "AIM-9";
                            }
                            if (me.NameOfMissile == "JDAM"){
                                missilename = "GBU-31";
                            }
                            if (me.NameOfMissile == "Aim-120"){
                                missilename = "AIM-120";
                            }
                            if (me.NameOfMissile == "Aim-260"){
                                missilename = "AIM-54";
                            }
                            setprop("sim/multiplay/chat", sprintf(""~missilename~" exploded: %.1f meters from: "~me.Tgt.get_Callsign()~":.....", 0.3));
                        }
                    }
                    else
                    {
                        var missilename = "invalid weapon";
                        setprop("/sim/messages/atc", phrase);
                                                        if (getprop("payload/armament/oldmsg") == 1){
                                                            if (me.NameOfMissile == "Aim-9x"){
                                                                missilename = "AIM-9";
                                                            }
                                                            if (me.NameOfMissile == "Aim-120"){
                                                                missilename = "AIM-120";
                                                            }
                                                            if (me.NameOfMissile == "Aim-260"){
                                                                missilename = "AIM-54";
                                                            }
            setprop("sim/multiplay/chat", sprintf(""~missilename~" exploded: %.1f meters from: "~me.Tgt.get_Callsign()~":.....", 0.3));
        }
                
                    }
                    me.animate_explosion();
                    me.Tgt = nil;
                    return(0);
                }
                else
                {
                    if(me.life_time > 3 and me.free == 0)
                    {
                        # Missile missed
                        me.free = 1;
                            setprop("payload/armament/flares", 0);
                    }
                }
            }
        }
        me.last_t_coord = me.t_coord;
        me.direct_dist_m = cur_dir_dist_m;
        return(1);
      }
    },

    check_t_in_fov: func(){
        # used only when not launched.
        # compute seeker total angular position clamped to seeker max total
        # angular rotation.
        me.seeker_dev_e += me.track_signal_e;
        me.seeker_dev_e = me.clamp_min_max(me.seeker_dev_e, me.max_seeker_dev);
        me.seeker_dev_h += me.track_signal_h;
        me.seeker_dev_h = me.clamp_min_max(me.seeker_dev_h, me.max_seeker_dev);
        # check target signal inside seeker FOV
        var e_d = me.seeker_dev_e - me.aim9_fov;
        var e_u = me.seeker_dev_e + me.aim9_fov;
        var h_l = me.seeker_dev_h - me.aim9_fov;
        var h_r = me.seeker_dev_h + me.aim9_fov;
        if(me.curr_tgt_e < e_d
            or me.curr_tgt_e > e_u
            or me.curr_tgt_h < h_l
            or me.curr_tgt_h > h_r)
        {
            # target out of FOV while still not launched, return to search loop.
            me.status = 0;
            #settimer(func(){ me.search()}, 2);
            me.Tgt = nil;
            SwSoundVol.setValue(vol_search);
            me.reset_seeker();
        }
        return(1);
    },
    
    search: func(c){
        var tgt = c;
        if (me.gpstarget == 1) {
            #screen.log.write("GPS active");
            var target = radar.GetTarget();
        } else {
            var target = radar.GetTarget();
        }

        if(me.status != 2)
        {
            var tempCoord = geo.aircraft_position();
        }
        else
        {
            var tempCoord = me.coord;
        }
        if(target == nil)
        {
        if (debugflight == 1) {
            
            print("There is no target! Firing just to shoot it");
        }
       me.status = 1;
       me.TgtLon_prop       =  getprop("/position/longitude-deg");
       me.TgtLat_prop       =  getprop("/position/latitude-deg");
       me.TgtAlt_prop       =  getprop("/position/altitude-ft");
       me.TgtHdg_prop       =  getprop("/orientation/heading-deg");
        if (debugflight == 1) {

       print("Assigned threat to self");
        }
       #print("TUTUTTUTUTU ", me.Tgt.get_Speed());
       if(me.free == 0 and me.life_time > me.Life)
       {
           settimer(func(){me.update_track()}, 0); # Was 2 before.
       }
        } 
        else {
        if (debugflight == 1) {

        print("Missile fired with a target.");
        }
        var total_elev  = tgt.get_total_elevation(OurPitch.getValue());    # deg.
        var total_horiz = tgt.get_deviation(OurHdg.getValue(), tempCoord); # deg.
        # check if in range and in the (square shaped here) seeker FOV.
        var abs_total_elev = math.abs(total_elev);
        var abs_dev_deg = math.abs(total_horiz);
        
        me.status = 1;
        me.Tgt = tgt;
        # Can GPS stuff be here?
        # if gps slaved override these with gps coords

        if (me.gpstarget == 1) {
        me.TgtLon_prop       = me.gpslat;
        me.TgtLat_prop       = me.gpslon;
        me.TgtAlt_prop       = me.gpsalt;
        me.TgtHdg_prop       = 0;   #getprop("/ai/closest/heading");
        } else {
            if (me.cmsfool == 0) {
                me.TgtLon_prop       = me.Tgt.get_Longitude; #getprop("/ai/closest/longitude");
                me.TgtLat_prop       = me.Tgt.get_Latitude;  #getprop("/ai/closest/latitude");
                me.TgtAlt_prop       = me.Tgt.get_altitude;  #getprop("/ai/closest/altitude");
                me.TgtHdg_prop       = me.Tgt.get_heading;   #getprop("/ai/closest/heading");
            } else {
                me.TgtLon_prop       = me.cmslon; #getprop("/ai/closest/longitude");
                me.TgtLat_prop       = me.cmslat;  #getprop("/ai/closest/latitude"); Lock on the flare
                me.TgtAlt_prop       = me.cmslon;  #getprop("/ai/closest/altitude");
                me.TgtHdg_prop       = 0;   #getprop("/ai/closest/heading");
            }
        }
        if(me.free == 0 and me.life_time > me.Life)
        {
            settimer(func(){me.update_track()}, 2);
        }
      }
    },
    
    reset_steering: func(){
        me.track_signal_e = 0;
        me.track_signal_h = 0;
    },

    reset_seeker: func(){
        me.curr_tgt_e     = 0;
        me.curr_tgt_h     = 0;
        me.seeker_dev_e   = 0;
        me.seeker_dev_h   = 0;
        #settimer(func(){ HudReticleDeg.setValue(0) }, 2);
        interpolate(HudReticleDev, 0, 2);
        me.reset_steering()
    },
    
    clamp_min_max: func(v, mm){
        if(v < -mm)
        {
            v = -mm;
        }
        elsif(v > mm)
        {
            v = mm;
        }
        return(v);
    },



    	extrapolate: func (x, x1, x2, y1, y2) {
    	return y1 + ((x - x1) / (x2 - x1)) * (y2 - y1);
	},


	clamp: func(v, min, max) { v < min ? min : v > max ? max : v },

	getTerrain: func (from, to) {
		me.xyz = {"x":from.x(),                  "y":from.y(),                 "z":from.z()};
        me.dir = {"x":to.x()-from.x(),  "y":to.y()-from.y(), "z":to.z()-from.z()};
        me.v = get_cart_ground_intersection(me.xyz, me.dir);
        if (me.v != nil) {
            me.terrain = geo.Coord.new();
            me.terrain.set_latlon(me.v.lat, me.v.lon, me.v.elevation);
            return me.terrain;
        }
        return nil;
	},

    
# TODO To be corrected...
    animation_flags_props: func(){
        # create animation flags properties.
        var msl_path = "armament/MatraMICA/flags/msl-id-" ~ me.ID;
        me.msl_prop = props.globals.initNode( msl_path, 1, "BOOL");
        var smoke_path = "armament/MatraMICA/flags/smoke-id-" ~ me.ID;
        me.smoke_prop = props.globals.initNode( smoke_path, 0, "BOOL");
        var explode_path = "armament/MatraMICA/flags/explode-id-" ~ me.ID;
        me.explode_prop = props.globals.initNode( explode_path, 0, "BOOL");
        var explode_smoke_path = "armament/MatraMICA/flags/explode-smoke-id-" ~ me.ID;
        me.explode_smoke_prop = props.globals.initNode( explode_smoke_path, 0, "BOOL");
    },
    
    animate_explosion: func(){
        var info = geodinfo(me.coord.lat(), me.coord.lon());
        setprop("damage/sounds/nearby-explode-on", 0);
        var Dapath = me.missile_Explosion;
        if (info == nil) {
			print("Nil, Regular ground");
        } elsif (info[1] == nil) {
			print("Building go bye bye!!");
		} elsif (!info[1].solid) {
		 	print("Splash!");
            if (me.isbomb == 1) {
                # only allwo bomb
                var Dapath = "Aircraft/F-22/Models/Effects/MissileExplosion/water.xml";
            }
            
		}

        if(me.model.getNode("path", 1).getValue() != Dapath)
        {
            #print(Dapath);
            me.reload_model(Dapath);
        }
        #me.msl_prop.setBoolValue(0);
        #me.smoke_prop.setBoolValue(0);
        #me.explode_prop.setBoolValue(1);
        #settimer( func(){ me.explode_prop.setBoolValue(0)}, 0.5 );
        #settimer( func(){ me.explode_smoke_prop.setBoolValue(1)}, 0.5 );
        #settimer( func(){ me.explode_smoke_prop.setBoolValue(0)}, 3 );
        setprop("damage/sounds/missile-hit", 1);
    },


    active: {},
    
};

# Create impact report.

# altitde-agl-ft DOUBLE
# impact
#        elevation-m DOUBLE
#        heading-deg DOUBLE
#        latitude-deg DOUBLE
#        longitude-deg DOUBLE
#        pitch-deg DOUBLE
#        roll-deg DOUBLE
#        speed-mps DOUBLE
#        type STRING
# valid "true" BOOL

var impact_report = func(pos, mass_slug, string){
    
    # Find the next index for "ai/models/model-impact" and create property node.
    var n = props.globals.getNode("ai/models", 1);
    for(var i = 0 ; 1 ; i += 1)
    {
        if(n.getChild(string, i, 0) == nil)
        {
            break;
        }
    }
    var impact = n.getChild(string, i, 1);
    
    impact.getNode("impact/elevation-m", 1).setValue(pos.alt() * FT2M);
    impact.getNode("impact/latitude-deg", 1).setValue(pos.lat());
    impact.getNode("impact/longitude-deg", 1).setValue(pos.lon());
    impact.getNode("mass-slug", 1).setValue(mass_slug);
    #impact.getNode("speed-mps", 1).setValue(speed_mps);
    impact.getNode("valid", 1).setBoolValue(1);
    impact.getNode("impact/type", 1).setValue("terrain");
    
    var impact_str = "/ai/models/" ~ string ~ "[" ~ i ~ "]";
    setprop("ai/models/model-impact", impact_str);
}

steering_speed_G = func(steering_e_deg, steering_h_deg, s_fps, mass, dt)
{
    # get G number from steering (e, h) in deg, speed in ft/s and mass in slugs.
    var steer_deg = math.sqrt((steering_e_deg * steering_e_deg) + (steering_h_deg * steering_h_deg));
    var radius_ft = math.abs(s_fps / math.cos((90 - steer_deg) * D2R));
    var g = (mass * s_fps * s_fps / radius_ft * dt) / g_fps;
    #print("#### R = ", radius_ft, " G = ", g);
    return(g);
}

var max_G_Rotation = func(steering_e_deg, steering_h_deg, s_fps, mass, dt, gMax){
    # get G number from steering (e, h) in deg, speed in ft/s and mass in slugs.
    # this function is for calculate the maximum angle without overload G
    
    var steer_deg = math.sqrt((steering_e_deg * steering_e_deg) + (steering_h_deg * steering_h_deg));
    var radius_ft = math.abs(s_fps / math.cos(90 - steer_deg));
    var g = (mass * s_fps * s_fps / radius_ft * dt) / g_fps;
    
    # isolation of Radius
    if(s_fps < 1)
    {
        s_fps = 1;
    }
    var radius_ft2 = (mass * s_fps * s_fps * dt) / ((gMax * 0.9) * g_fps);
    if(math.abs(s_fps/radius_ft2) < 1)
    {
        var steer_rad_theoric = math.acos(math.abs(s_fps / radius_ft2));
        var steer_deg_theoric = 90 - (steer_rad_theoric * R2D);
    }
    else
    {
        var steer_rad_theoric = 1;
        var steer_deg_theoric = 1;
    }
    var radius_ft_th = math.abs(s_fps / math.cos((90 - steer_deg_theoric) * D2R));
    var g_th = (mass * s_fps * s_fps / radius_ft_th * dt) / g_fps;
    #print ("Max G ", gMax, " Actual G ", g, "steer_deg_theoric ", steer_deg_theoric);
    return(steer_deg_theoric / steer_deg);
}

# HUD clamped target blinker
# @TODO : Make a SW Recticle for f22
SW_reticle_Blinker = aircraft.light.new("sim/model/f-14b/lighting/hud-sw-reticle-switch", [0.1, 0.1]);
#setprop("sim/model/f-14b/lighting/hud-sw-reticle-switch/enabled", 1);

var nextGeoloc = func(long, lat, heading, speed, dt, alt=100){
    # lng & lat & heading, in degree, speed in nm
    # this function should send back the futures lng lat
    var distance = speed * dt ; # should be a distance in meters
    #print("distance ", distance);
    # much simpler than trigo
    var NextGeo = geo.Coord.new().set_latlon(long, lat, alt);
    NextGeo.apply_course_distance(heading, distance);
    return NextGeo;
}

var MPReport = func(){
    if(MPMessaging.getValue() == 1)
    {
        MPMessaging.setBoolValue(0);
    }
    else
    {
        MPMessaging.setBoolValue(1);
    }
    var phrase = (MPMessaging.getValue()) ? "Activated" : "Desactivated";
    phrase = "MP messaging : " ~ phrase;
    setprop("/sim/messages/atc", phrase);
}

var hitloop = func() {
    foreach (var item; hitqueue.vector) {
        var ammount = hitqueue.size();
        if (ammount > 1) {
            print("Hitqueue: " ~ ammount ~ " hits left to brodcast");
            if (item != nil and item != "hits") {
                print("This is a damage msg!");
                var msg = item;
                # NOTE: Crater hits dont have RemoteCallsign
                #("Sending hit to: " ~ msg.RemoteCallsign ~ "");
                notifications.hitBridgedTransmitter.NotifyAll(msg);
                print("Hit sent!");
                hitqueue.pop(1); # Pop the first msg
                break;
            }
        }
    }
}

hittimer = maketimer(1,hitloop);
hittimer.start();
