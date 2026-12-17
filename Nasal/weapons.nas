print("LOADING weapons.nas...");
################################################################################
#
#                        F-22 WEAPONS SETTINGS
#							Thanks to the m2005-5's developpers
#                          and Special thanks to Developer0607! (Ghost)
#                          This code is now mainly edited by racerretrocoder (Phoenix)
################################################################################

var dt = 0;
var isFiring = 0;
var splashdt = 0;
var MPMessaging = props.globals.getNode("/payload/armament/msg", 1);



# Multishot stuff
setprop("controls/armament/multishot/auto",1);
setprop("controls/armament/multishot/callsign1","");
setprop("controls/armament/multishot/callsign2","");
setprop("controls/armament/multishot/callsign3","");
setprop("controls/armament/multishot/callsign4","");
setprop("controls/armament/multishot/callsign5","");
setprop("controls/armament/multishot/callsign6","");
setprop("controls/armament/multishot/callsign7","");
setprop("controls/armament/multishot/callsign8","");
setprop("controls/armament/multishot/numcallsign",8);
setprop("controls/armament/multishot/message","Multishot Disabled");
setprop("controls/armament/multishot/lockattempts",0);
setprop("controls/armament/multishotstate",0);
setprop("controls/armament/missile/multishot",0);
setprop("controls/armament/gunlag",0); # Delay of the flap to stay open
setprop("controls/armament/gun-trigger-no-delay",0);
# Radar functions

var attemptmultilock = func(csind) {
  var lockattempts = getprop("controls/armament/multishot/lockattempts");
  var total = 100; # 100 attempts for each is ok
  var mpid = 0;
  for(var i = 0; i < total; i += 1) {
      print("In multilock | I | looking for");
      print(i);
      print(getprop("controls/armament/multishot/callsign" ~ csind ~ ""));
      # Cycle the radar
      radar.next_Target_Index(1,1); # Dont print w/ lock.
      var cs = getprop("instrumentation/radar/cs");
      if (getprop("controls/armament/multishot/callsign" ~ csind ~ "") == cs and cs != "" and getprop("controls/armament/multishot/callsign" ~ csind ~ "") != "") {
          print("multilock loop: Radar locked successfully! Firing weapon...");
          # Radar locked on callsign[csind]
          # ready to shoot
          var missile = getprop("controls/missile");
          setprop("controls/missile", !missile);
          m2000_load.SelectNextPylon();
          f22.fire(0,0); # Open the bay doors of the currently selected weapon
          var pylon = getprop("/controls/armament/missile/current-pylon");
          m2000_load.dropLoad(pylon);
          screen.log.write("Multishot Weapon Fired!");
          print("Should fire Missile");
          setprop("/controls/armament/missile-trigger", 1);
          return 1; # Success
        }
    }
    #screen.log.write("failed to lock onto:");
    #screen.log.write(getprop("controls/armament/multishot/callsign" ~ csind ~ ""));
    return 0;

}


var multishotradar = func() {
    setprop("instrumentation/radar/cs","");
    # refresh the radar and add it to the list
    radar.next_Target_Index(1,0); # dont print w/ no lock.
    var radarcallsign = getprop("instrumentation/radar/cs");
    var numcallsign = getprop("controls/armament/multishot/numcallsign");
    setprop("controls/armament/multishot/callsign" ~ numcallsign ~ "",radarcallsign);
}

var multishot = func() {
    setprop("instrumentation/radar/cs","");
    # Fire the weapons at the Designated Targets
    var multishotstate = getprop("controls/armament/multishotstate");
    if (multishotstate == 0) {
        return 0;
    }
    # Refresh the weapons
    var weaponname = getprop("controls/armament/selected-weapon");
    missile.Loading_missile(weaponname);
    var amnt = getprop("controls/armament/missile/multishot");
    var numcallsign = getprop("controls/armament/multishot/numcallsign");
    if (amnt != 0) {
        print("Ready for a multishot!");
        for(var i = 1; i < numcallsign+1; i += 1) {
            print("IN MULTISHOT LOOP i:"~i~"");
            var lockresult = attemptmultilock(i); 
        }
        
    } else {
        screen.log.write("The currently selected weapon cant be used with Multishot")
    }
}

var multishotreset = func() {
    screen.log.write("Multishot Reset and disabled");
    setprop("controls/armament/multishot/callsign1","");
    setprop("controls/armament/multishot/callsign2","");
    setprop("controls/armament/multishot/callsign3","");
    setprop("controls/armament/multishot/callsign4","");
    setprop("controls/armament/multishot/callsign5","");
    setprop("controls/armament/multishot/callsign6","");
    setprop("controls/armament/multishot/callsign7","");
    setprop("controls/armament/multishot/callsign8","");
    setprop("controls/armament/multishot/numcallsign",8);
    setprop("controls/armament/multishotstate",0);
    setprop("controls/armament/multishot/message","Multishot Disabled");
}
var multishotprev = func() {
    var numcallsign = getprop("controls/armament/multishot/numcallsign");
    if (numcallsign != 1) {
        setprop("controls/armament/multishot/numcallsign",numcallsign - 1);
    } else {
        screen.log.write("At first target!");
    }
}
var multishotnext = func() {
    var numcallsign = getprop("controls/armament/multishot/numcallsign");
    if (numcallsign != 8) {
        setprop("controls/armament/multishot/numcallsign",numcallsign + 1);
    } else {
        screen.log.write("At last target!");
    }
}

var multishottoggle = func() {
    # Refresh the weapons
    var weaponname = getprop("controls/armament/selected-weapon");
    missile.Loading_missile(weaponname);
    var numcallsign = getprop("controls/armament/multishotstate");
    if (numcallsign == 0) {
        setprop("controls/armament/multishotstate",1);
        screen.log.write("Multishot Enabled");
        setprop("controls/armament/multishot/message","Multishot Enabled");
    } else {
        setprop("controls/armament/multishotstate",0);
        screen.log.write("Multishot Disabled");
        setprop("controls/armament/multishot/message","Multishot Disabled");
    }
}

var checkburst = func() {
    if (getprop("ai/submodels/submodel[0]/count") == 0) {
        autostopFiring();
        setprop("ai/submodels/submodel[0]/count",50);
        reset.stop();
    }
}
reset = maketimer(0,checkburst);


#
#
#    Controls
#
#

var gunlagmain = func() {
    var trig = getprop("/controls/armament/gun-trigger-no-delay");
    var flap = getprop("/fdm/jsbsim/fcs/gun-main");
    if (trig == 1 and flap == 1) {
        setprop("/controls/armament/gun-trigger", 1);
    } else {
        setprop("/controls/armament/gun-trigger", 0);
    }
}


gunlagshoot = maketimer(0,gunlagmain);
gunlagshoot.start();


# Trigger


fire_MG = func() { 
    var elec = getprop("fdm/jsbsim/fcs/engine-gen-spin-output");
    if (elec) {
        var time = getprop("/sim/time/elapsed-sec");
        if(getprop("/sim/failure-manager/systems/wcs/failure-level"))return;
        if (getprop("controls/armament/trigger") == 0){return;}
        if(getprop("/controls/armament/stick-selector") == 1)
        {
            # guns
            if (getprop("controls/armament/master-arm") == 1 and getprop("ai/submodels/submodel[1]/count") != 0) {
            isFiring = 1;

            setprop("controls/armament/gun-trigger-no-delay",1);
            setprop("controls/armament/gunlag",1);
            flap_timer.start();
            #settimer(autostopFiring, 0.47); # Fast burst
            reset.start();
            } else {
                screen.log.write("Master arm is not armed or the gun is out of ammo");
            }
        }
        if(getprop("/controls/armament/stick-selector") == 2)
        {
            # missiles
                if (getprop("controls/armament/master-arm") == 1) {
                # multishot check
                if (getprop("controls/armament/multishotstate") == 1){
                    print("Multiple Target Shot!");
                    multishot();
                } else {
                    # Normal Control
                # var time = getprop("/sim/time/elapsed-sec");
                    if(1==1) # missile delay. only shoot missiles every 0.5 seconds
                    {
                        dt = time;
                        screen.log.write("Trigger!");
                        f22.fire(0,0); # Open the bay doors of the currently selected weapon
                        f22.firemsluntill(); # Auto fire the missile
                    }
                }
            } else {
                screen.log.write("Master arm is not armed");
            }
        }
    }
}
# Pickle
fire_MG_pic = func() {  # b would be in the ()
    var elec = getprop("fdm/jsbsim/fcs/engine-gen-spin-output");
    if (elec) {
        var time = getprop("/sim/time/elapsed-sec");
        if(getprop("/sim/failure-manager/systems/wcs/failure-level"))return;
        if (getprop("controls/armament/pickle") == 0){return;} #hmmm
            if (getprop("controls/armament/master-arm") == 1) {
                # Multishot check
            if (getprop("controls/armament/multishotstate") == 1){
                print("Multiple Target Shot!");
                multishot();
            } else {
            # var time = getprop("/sim/time/elapsed-sec");  
            if(1==1) # Adjust this 0 for limit on how many missiles you can shoot at once speed limit  time - dt > 0
                {
                    dt = time;
                    screen.log.write("Pickle!");
                    f22.fire(0,0); # Open the bay doors of the currently selected weapon
                    f22.firemsluntill(); # Auto fire the missile
                }
            }
        } else {
            screen.log.write("Master arm is not armed");
        }
    }

}



var autostopFiring = func() {
    setprop("/controls/armament/missile-trigger", 0);
    setprop("/controls/armament/gun-trigger", 0);
    setprop("controls/armament/gun-trigger-no-delay",0);
    isFiring = 0;
}


var flapreset = func() {
    # after seconds. reset the flap
    setprop("controls/armament/gunlag",0);
    flap_timer.stop();
}


flap_timer = maketimer(8, flapreset);


var stopFiring = func() {
    if (getprop("controls/armament/trigger") == 0) {

        setprop("/controls/armament/missile-trigger", 0);
    setprop("/controls/armament/gun-trigger", 0);
    setprop("controls/armament/gun-trigger-no-delay",0);
    isFiring = 0;
    }
}

gun_timer = maketimer(0.01, stopFiring);
gun_timer.start();

reload = func() {
    setprop("/ai/submodels/submodel/count",    50);
    setprop("/ai/submodels/submodel[1]/count", 480);
    setprop("/ai/submodels/submodel[2]/count", 480);
    setprop("/ai/submodels/submodel[3]/count", 480);
    setprop("/ai/submodels/submodel[4]/count", 480);
    setprop("/ai/submodels/submodel[5]/count", 480);
    setprop("/ai/submodels/submodel[6]/count", 480);
    setprop("/ai/submodels/submodel[7]/count", 480);
    setprop("/f22/flare",200);
    setprop("/f22/chaff",200);
    screen.log.write("Reloaded guns and countermessures! Repaired damage aswell.");
}


input = {
  elapsed:          "/sim/time/elapsed-sec",
  impact:           "/ai/models/model-impact",
};

foreach(var name; keys(input)) {
      input[name] = props.globals.getNode(input[name], 1);
}

var last_impact = 0;

var hit_count = 0;

#gun hits

var hits_count = 0;
var hit_timer  = nil;
var hit_callsign = "";

var Mp = props.globals.getNode("ai/models");
var valid_mp_types = {
    multiplayer: 1, tanker: 1, aircraft: 1, ship: 1, groundvehicle: 1,
};

# Find a MP aircraft close to a given point (code from the Mirage 2000, and from F-16 Viper)
var findmultiplayer = func(targetCoord, dist) {
    if(targetCoord == nil) return nil;

    var raw_list = Mp.getChildren();
    var SelectedMP = nil;
    foreach(var c ; raw_list)
    {
        var is_valid = c.getNode("valid");
        if(is_valid == nil or !is_valid.getBoolValue()) continue;

        var type = c.getName();

        var position = c.getNode("position");
        var name = c.getValue("callsign");
        if(name == nil or name == "") {
            # fallback, for some AI objects
            var name = c.getValue("name");
        }
        if(position == nil or name == nil or name == "" or !contains(valid_mp_types, type)) continue;

        var lat = position.getValue("latitude-deg");
        var lon = position.getValue("longitude-deg");
        var elev = position.getValue("altitude-ft") * FT2M;

        if(lat == nil or lon == nil or elev == nil) continue;

        MpCoord = geo.Coord.new().set_latlon(lat, lon, elev);
        var tempoDist = MpCoord.direct_distance_to(targetCoord);
        if(dist > tempoDist) {
            dist = tempoDist;
            SelectedMP = name;
        }
    }
    return SelectedMP;
}

var bullet_interval = 0.5;

var isWithin = func(val, target, tolerance) {
    if (math.abs(val - target) <= tolerance) {
        return 1;
    }
    else {
        return 0;
    }
}

var gunsim_hit_info = func {
    var hit_info = {};

    var curr_time = getprop("/sim/time/elapsed-sec");
    var impact = props.globals.getNode("/payload/armament/guns/impact/");

    var callsigns = [];
    var hitboxnums = [];

    foreach (var bullet; impact.getChildren("bullet")) {
        var bullet_valid = isWithin(bullet.getValue("hit_time"), curr_time, bullet_interval);
        # Populate callsigns
        if (bullet_valid) {
            var curr_call = bullet.getValue("hit_callsign");
            if (!contains(callsigns, curr_call)) {
                append(callsigns, curr_call);
            }
        }
        # Populate hitboxnums
        if (bullet_valid and contains(callsigns, bullet.getValue("hit_callsign"))) {
            var curr_hitboxnum = bullet.getValue("hit_hitboxnum");
            if (!contains(hitboxnums, curr_hitboxnum)) {
                append(hitboxnums, bullet.getValue("hit_hitboxnum"));
            }
        }
    }

    # Find hitcount (amount of hits on each hitboxnum for each callsign)
    forindex (var i; callsigns) {
        hit_info[callsigns[i]] = {};
        forindex (var j; hitboxnums) {
            var hit_count = 0;
            foreach (var bullet; impact.getChildren("bullet")) {
                var bullet_valid = isWithin(bullet.getValue("hit_time"), curr_time, bullet_interval);
                if (bullet_valid and bullet.getValue("hit_callsign") == callsigns[i] and bullet.getValue("hit_hitboxnum") == hitboxnums[j]) {
                    hit_count += 1;
                    bullet.remove();
                }
                elsif (!bullet_valid) {
                    # Remove old/spurious bullets
                    bullet.remove();
                }
            }
            hit_info[callsigns[i]][hitboxnums[j]] = hit_count;
        }
    }

    return hit_info;
}

var findMpPathCallsign = func(targetCall) {
    var callsigns = props.globals.getNode("ai/models").getChildren("multiplayer");

    foreach (var callsign; callsigns) {
        if (callsign.getNode("valid").getValue() and callsign.getNode("callsign").getValue() == targetCall) {
            return callsign.getNode("sim/model/path");
        }
    }
}

var gunsim_impact_listener = func {
    var hit_info = gunsim_hit_info();

    # Send a hit for each hitbox and callsign
    foreach (var callsign; keys(hit_info)) {
        var hitPlayer = findMpPathCallsign(callsign);
        if (hitPlayer != nil and contains(gundb.gunsimDatabase, damage.getModel(hitPlayer))) {
            foreach (var hitbox; keys(hit_info[callsign])) {
                if (hit_info[callsign][hitbox] > 0) {
                    # Change the typeOrd when you implement it in gunsim
                    gunsim_hitmessage("M61A1 shell", callsign, num(hitbox), hit_info[callsign][hitbox]);
                    screen.log.write("Now hitting: " ~ callsign ~ " with: " ~ hit_info[callsign][hitbox] ~ " M61A1 shells on the #" ~ num(hitbox) ~ " hitbox.");
                }
            }
        }
    }
}

var gunsim_hitmessage = func(typeOrd, hit_callsign, hitposnum, hit_count) {
    #print("inside hitmessage");
    var phrase = typeOrd ~ " hit: " ~ hit_callsign ~ " on the " ~ hitposnum ~ " hitbox " ~ hit_count ~ " times";
    if (getprop("payload/armament/msg") == 1) {
        #armament.defeatSpamFilter(phrase);
        var msg = notifications.ArmamentNotification.new("mhit", 4, -1*(damage.shells[typeOrd][0]+1));
        msg.RelativeAltitude = hitposnum;
        msg.Bearing = 10;
        msg.Distance = hit_count;
        msg.RemoteCallsign = hit_callsign;
        print("Sending damage over MP!");
        screen.log.write("You hit the target lol");
        missile.hitqueue.append(msg);
        damage.damageLog.push("You hit "~hit_callsign~" on the "~hitposnum~" hitbox "~hit_count~" times");
    } else {
        setprop("/sim/messages/atc", phrase);
    }
    hit_callsign = "";
    hit_timer = nil;
    hit_count = 0;
}

var impact_listener = func {
    var ballistic_name = props.globals.getNode("/ai/models/model-impact").getValue();
    var ballistic = props.globals.getNode(ballistic_name, 0);
    if (ballistic != nil and ballistic.getName() != "munition") {
        var typeNode = ballistic.getNode("impact/type");
        if (typeNode != nil and typeNode.getValue() != "terrain") {
            var lat = ballistic.getNode("impact/latitude-deg").getValue();
            var lon = ballistic.getNode("impact/longitude-deg").getValue();
            var elev = ballistic.getNode("impact/elevation-m").getValue();
            var impactPos = geo.Coord.new().set_latlon(lat, lon, elev);
            var target = findmultiplayer(impactPos, 80);

            if (target != nil and !contains(gundb.gunsimDatabase, damage.getModel(findMpPathCallsign(target)))) {
                var typeOrd = ballistic.getNode("name").getValue();
                if(target == hit_callsign) {
                    # Previous impacts on same target
                    hits_count += 1;
                }
                else {
                    if (hit_timer != nil) {
                        # Previous impacts on different target, flush them first
                        hit_timer.stop();
                        hitmessage(typeOrd);
                    }
                    hits_count = 1;
                    hit_callsign = target;
                    hit_timer = maketimer(1, func {hitmessage(typeOrd,hit_callsign,hits_count);});
                    hit_timer.singleShot = 1;
                    hit_timer.start();
                }
            }
        }
    }
}

var hitmessage = func(typeOrd,callsign,hits) {
    #print("inside hitmessage");
    var phrase = "M61A1 shell" ~ " hit: " ~ callsign ~ ": " ~ hits ~ " hits";
    if (getprop("payload/armament/msg") == 1) {
      #setprop("/sim/multiplay/chat", phrase);   Old damage system
        #armament.defeatSpamFilter(phrase);
    print("Guns hit target: ",hits);
        var msg = notifications.ArmamentNotification.new("mhit", 4, -1*(damage.shells["M61A1 shell"][0]+1));
        msg.RelativeAltitude = 0;
        msg.Bearing = 0;
        msg.Distance = hits;
        msg.RemoteCallsign = callsign;
        # notifications.hitBridgedTransmitter.NotifyAll(msg);
        # Use missile system hitqueue instead!
        missile.hitqueue.append(msg);
        damage.damageLog.push("You hit "~callsign~" with "~"M61A1 shells"~", "~hits~" times.");
    } else {
        setprop("/sim/messages/atc", phrase);
    }
    hit_callsign = "";
    hit_timer = nil;
    hits_count = 0;
}

# Setup gunsim impact listner
var get_all_bullets = maketimer(bullet_interval, gunsim_impact_listener);
get_all_bullets.singleShot = 1;

setlistener("/payload/armament/guns/impact/hit_time", func {
                                                print("GunTime: " ~ getprop("/payload/armament/guns/impact/hit_time"));
                                                print("SimTime: " ~ getprop("/sim/time/elapsed-sec"));
                                                if (!get_all_bullets.isRunning) {
                                                    get_all_bullets.start();
                                                }
                                            }, 0, 1);

# setup impact listener
setlistener("/ai/models/model-impact", impact_listener, 0, 0);
setprop("/controls/armament/target-selected",0);
setprop("/controls/armament/weapon-selected",0);
var pickle = func() {
    if (getprop("controls/armament/pickle") == 1) {
        print("pickle on");
    } else {
        print("pickle off");
    }
}



setlistener("/controls/armament/trigger",fire_MG);
setlistener("/controls/armament/pickle",fire_MG_pic);





var switch_target = func(){
    if(getprop("/controls/armament/target-selected") == 1) {
        radar.next_Target_Index();
        setprop("/controls/armament/target-selected", 0);   
    }
    if(getprop("/controls/armament/target-selected") == -1) {
        radar.previous_Target_Index();
        setprop("/controls/armament/target-selected", 0);   
    }
}

# Target switch
setlistener("/controls/armament/target-selected",switch_target);


var switch_weapon = func(){
    if(getprop("/controls/armament/weapon-selected") == 1) {
        # AA
        setprop("/controls/missile", 3);
        if (getprop("/controls/armament/selected-weapon") == "none"){
            setprop("/controls/armament/selected-weapon","Aim-120");
            setprop("/controls/armament/selected-weapon-digit",2);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
            
        }
        if (getprop("/controls/armament/selected-weapon") == "GBU-39"){
            setprop("/controls/armament/selected-weapon","Aim-120");
            setprop("/controls/armament/selected-weapon-digit",2);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
            
        }
        if (getprop("/controls/armament/selected-weapon") == "JDAM"){
            setprop("/controls/armament/selected-weapon","Aim-120");
            setprop("/controls/armament/selected-weapon-digit",2);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        if (getprop("/controls/armament/selected-weapon") == "Aim-9x"){
            setprop("/controls/armament/selected-weapon","Aim-120");
            setprop("/controls/armament/selected-weapon-digit",2);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        if (getprop("/controls/armament/selected-weapon") == "Aim-120"){
            setprop("/controls/armament/selected-weapon","Aim-260");
            setprop("/controls/armament/selected-weapon-digit",4);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);  
            return 0;
        }
        if (getprop("/controls/armament/selected-weapon") == "Aim-260"){
            setprop("/controls/armament/selected-weapon","Aim-9x");
            setprop("/controls/armament/selected-weapon-digit",1);
            screen.log.write("Joystick: A/A Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        setprop("/controls/baydoors/AIM120", 0);setprop("/controls/baydoors/AIM120lock", 0);
        setprop("/controls/missile", 3);
        setprop("/controls/armament/weapon-selected", 0);   
    }
    if(getprop("/controls/armament/weapon-selected") == -1) {
        setprop("/controls/missile", 3);
        # AG
        if (getprop("/controls/armament/selected-weapon") == "none" or getprop("/controls/armament/selected-weapon") == "Aim-120" or getprop("/controls/armament/selected-weapon") == "Aim-260" or getprop("/controls/armament/selected-weapon") == "Aim-9x"){
            setprop("/controls/armament/selected-weapon","GBU-39");
            setprop("/controls/armament/selected-weapon-digit",3);
            screen.log.write("Joystick: A/G Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        if (getprop("/controls/armament/selected-weapon") == "GBU-39"){
            setprop("/controls/armament/selected-weapon","JDAM");
            setprop("/controls/armament/selected-weapon-digit",4);
            screen.log.write("Joystick: A/G Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        if (getprop("/controls/armament/selected-weapon") == "JDAM"){
            setprop("/controls/armament/selected-weapon","GBU-39");
            setprop("/controls/armament/selected-weapon-digit",1);
            screen.log.write("Joystick: A/G Selected: "~getprop("/controls/armament/selected-weapon")~"");
            setprop("/controls/armament/weapon-selected", 0);   
                            var weaponname = getprop("controls/armament/selected-weapon");
                 missile.Loading_missile(weaponname);
            return 0;
        }
        setprop("/controls/baydoors/AIM120", 0);setprop("/controls/baydoors/AIM120lock", 0);
        
        setprop("/controls/armament/weapon-selected", 0);   
    }
}

#switch_weapon();
#print("ae");

var flrset = func() {
    setprop("/controls/flare",3);
    flareresettimer.stop();
}
setprop("/controls/flare",3);
flareresettimer = maketimer(2,flrset);

var missile_reject = func(){
    print("Reject pressed");
    if (getprop("/controls/armament/missile-reject") == 1) {
        #screen.log.write("Reject!");
        CMS.updatecms();
        CMS.trigger();
        setprop("/controls/armament/missile-reject",0);
        setprop("/controls/flare",!getprop("/controls/flare")); # sound
        flareresettimer.start();
    }
}


setlistener("/controls/armament/missile-reject",missile_reject);


var stickreporter = func(){
    if(getprop("/controls/armament/stick-selector") == 1)screen.log.write("Selected M61A2 Vulcon.",1,0.4,0.4);
    else{screen.log.write("Selected missiles.",1,0.4,0.4);}
}
setlistener("/controls/armament/stick-selector",stickreporter);

switch_weapon_timer = maketimer(0,switch_weapon);
switch_weapon_timer.start();

