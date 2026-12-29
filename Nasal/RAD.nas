# Front controls numpad system
# Along with datalink coordnites, and the PRF System
# And now the situational awareness system is here too!
# ... I have no clue on why i named this file RAD.nas 

# xd

# version 21

setprop("controls/PRF/cursorspeedz",0.008);
setprop("controls/PRF/cursorspeedx",1);
print("Loading Front Controls...");
setprop("controls/PRF/range",5);
setprop("controls/radar/currentslot", 1);
setprop("controls/radar/slots/lat", 1);
setprop("controls/radar/slots/lon", 1);
setprop("controls/radar/slots/alt", 1);

setprop("controls/PRF/cursorspeedz",0.005);
setprop("controls/PRF/cursorspeedx",1);

setprop("controls/wep/maincoord/lat","0.0");
setprop("controls/wep/maincoord/lon","0.0");
setprop("controls/wep/maincoord/alt","0.0");
setprop("controls/wep/infoa","");
setprop("controls/wep/infob","");
setprop("controls/wep/infoc","");
getprop("controls/wep/maincoord/actual/lat",0.1);
getprop("controls/wep/maincoord/actual/lon",0.1);
getprop("controls/wep/maincoord/actual/alt",0.1);
   #
   #
   #
   #
   #radar.RangeSelected.setValue(0);
var radarmode = func() {
  gps.stop();
  screen.log.write("GPS Disabled");
  setprop("controls/radar/weaponcoords", 0);
  radar.RangeSelected.setValue(40); # re-enable the radar
}

setprop("controls/wep/maincoord/actual/lat",0);
setprop("controls/wep/maincoord/actual/lon",0);
setprop("controls/wep/maincoord/actual/alt",0);

var gpsloop = func() {
  print("gps loop!");
  setprop("controls/radar/weaponcoords", 1);
  setprop("controls/radar/gpslock/lat", getprop("controls/wep/maincoord/actual/lat")); 
  setprop("controls/radar/gpslock/lon", getprop("controls/wep/maincoord/actual/lon")); 
  setprop("controls/radar/gpslock/alt", getprop("controls/wep/maincoord/actual/alt")); 
}

var ae = func() {
  var lat = getprop("controls/wep/maincoord/actual/lat");
  var lon = getprop("controls/wep/maincoord/actual/lon");
  var alt = getprop("controls/wep/maincoord/actual/alt");
  setprop("controls/wep/maincoord/lat",str(lat));
  setprop("controls/wep/maincoord/lon",str(lon));
  setprop("controls/wep/maincoord/alt",str(alt));

}

gps = maketimer(0.1,gpsloop);
main = maketimer(0.1,ae);
main.start();
var gpsmode = func() {
  screen.log.write("GPS Enabled");
  gps.start();
}

var fromfcr = func() {
  var callsign = radar.tgts_list[radar.Target_Index].Callsign.getValue();
  if (callsign != nil) {
    screen.log.write("Got GPS coordnites from "~callsign~"",0,1,0);
    var mpid = misc.smallsearch(callsign);
    var lat = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/latitude-deg");
    var lon = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/longitude-deg");
    var alt = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/altitude-ft");
    setprop("controls/radar/datarec/lat", lat);
    setprop("controls/radar/datarec/lon", lon);
    setprop("controls/radar/datarec/alt", alt);
    setprop("controls/wep/maincoord/actual/lat", lat);
    setprop("controls/wep/maincoord/actual/lon", lon);
    setprop("controls/wep/maincoord/actual/alt", alt);
  }
}

var fromsit = func() {
  if (getprop("controls/PRF/selection/SAM") != -1) {
    var sel = getprop("controls/PRF/selection/SAM");
    var lat = getprop("controls/PRF/circles/circle[" ~ sel ~ "]/lat");
    var lon = getprop("controls/PRF/circles/circle[" ~ sel ~ "]/lon");
    var alt = 0;
    var coord = coordsetup(lat,lon,alt);
    var alt = coord.alt()*M2FT;
    setprop("controls/wep/maincoord/actual/lat", lat);
    setprop("controls/wep/maincoord/actual/lon", lon);
    setprop("controls/wep/maincoord/actual/alt", alt);
  } elsif (getprop("controls/PRF/selection/STPT") != -1) {
    var sel = getprop("controls/PRF/selection/STPT");
    var lat = getprop("controls/PRF/stpt/stpt[" ~ sel ~ "]/lat");
    var lon = getprop("controls/PRF/stpt/stpt[" ~ sel ~ "]/lon");
    var alt = getprop("controls/PRF/stpt/stpt[" ~ sel ~ "]/alt-ft");
    var coord = coordsetup(lat,lon,alt);
    var alt = coord.alt()*M2FT;
    setprop("controls/wep/maincoord/actual/lat", lat);
    setprop("controls/wep/maincoord/actual/lon", lon);
    setprop("controls/wep/maincoord/actual/alt", alt);
  }
}

var stptmaincoord = func() {
  var lat = getprop("controls/wep/maincoord/actual/lat");
  var lon = getprop("controls/wep/maincoord/actual/lon");
  var alt = getprop("controls/wep/maincoord/actual/alt"); # alt-ft
  create_stpt(coorsetup(lat,lon,alt), "SP");
}

# Create steerpoint
var create_stpt = func(coord, name="DL", color="255,255,0") {
  var stpts = getprop("/controls/PRF/stpt/ammount");
  var newstpt = stpts + 1;
  var lat = coord.lat();
  var lon = coord.lon(); 
  var alt = coord.alt()*M2FT;
  var newname = "" ~ name ~ "" ~ str(newstpt) ~ "";
  setprop("controls/PRF/stpt/stpt[" ~ newstpt ~ "]/name",newname);
  setprop("controls/PRF/stpt/stpt[" ~ newstpt ~ "]/lat",lat);
  setprop("controls/PRF/stpt/stpt[" ~ newstpt ~ "]/lon",lon);
  setprop("controls/PRF/stpt/stpt[" ~ newstpt ~ "]/alt-ft",alt);
  setprop("controls/PRF/stpt/stpt[" ~ newstpt ~ "]/color",color);
  # Start updating
  setprop("controls/PRF/stpt/ammount",newstpt);
  screen.log.write("Created new STPT: " ~ newname ~ "",0,1,0);
}


# Front controls numpad system
# Made by Phoenix

# namespace:  fc

var digit1 = nil;
var digit2 = nil;
var digit3 = nil;
var digit4 = nil;
var digit5 = nil;
var digit6 = nil;

# Buttons
# Left row from bottom to top

var setnum = func(num){

if (digit1 == nil) {
setprop("instrumentation/frontcontrols/digit1", num);
digit1 = num;
} elsif (digit2 == nil) {
setprop("instrumentation/frontcontrols/digit2", num);
digit2 = num;
} elsif (digit3 == nil) {
setprop("instrumentation/frontcontrols/digit3", num);
digit3 = num;
} elsif (digit4 == nil) {
setprop("instrumentation/frontcontrols/digit4", num);
digit4 = num;
} elsif (digit5 == nil) {
setprop("instrumentation/frontcontrols/digit5", num);
digit5 = num;
} elsif (digit6 == nil) {
setprop("instrumentation/frontcontrols/digit6", num);
digit6 = num;
}

}

var clearnum = func{

digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
setprop("instrumentation/frontcontrols/digit5", 0);
setprop("instrumentation/frontcontrols/digit6", 0);
print("clear");

}


var addtoslots = func{


#digit1 = 1;
#digit2 = 2;
#digit3 = 3;
#digit4 = 6;
#digit5 = 5;
#digit6 = 4;

# nil Detection
if (digit1 == nil) {
digit1 = 0;
} elsif (digit2 == nil) {
digit2 = 0;
} elsif (digit3 == nil) {
digit3 = 0;
} elsif (digit4 == nil) {
digit4 = 0;
} elsif (digit5 == nil) {
digit5 = 0;
} elsif (digit6 == nil) {
digit6 = 0;
}


var num1 = digit1;


var numfinal = num1;
print(numfinal);

setprop("controls/radar/currentslot", numfinal);
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
setprop("instrumentation/frontcontrols/digit5", 0);
setprop("instrumentation/frontcontrols/digit6", 0);

# Reset the system

digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;

}



var addtocomm1 = func{


#digit1 = 1;
#digit2 = 2;
#digit3 = 3;
#digit4 = 6;
#digit5 = 5;
#digit6 = 4;

# nil Detection
if (digit1 == nil) {
digit1 = 0;
} elsif (digit2 == nil) {
digit2 = 0;
} elsif (digit3 == nil) {
digit3 = 0;
} elsif (digit4 == nil) {
digit4 = 0;
} elsif (digit5 == nil) {
digit5 = 0;
} elsif (digit6 == nil) {
digit6 = 0;
}



# SUPER SMART!
var num1 = digit1 * 100000;
var num2 = digit2 * 10000;
var num3 = digit3 * 1000;
var num4 = digit4 * 100;
var num5 = digit5 * 10;
var num6 = digit6 * 1;

var numfinal = num1 + num2 + num3 + num4 + num5 + num6;
print(numfinal);

setprop("instrumentation/comm[0]/frequencies/standby-mhz", numfinal / 1000);
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
setprop("instrumentation/frontcontrols/digit5", 0);
setprop("instrumentation/frontcontrols/digit6", 0);

# Reset the system

digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;

}

var addtocomm2 = func{


#digit1 = 1;
#digit2 = 2;
#digit3 = 3;
#digit4 = 6;
#digit5 = 5;
#digit6 = 4;

# nil Detection
if (digit1 == nil) {
digit1 = 0;
} elsif (digit2 == nil) {
digit2 = 0;
} elsif (digit3 == nil) {
digit3 = 0;
} elsif (digit4 == nil) {
digit4 = 0;
} elsif (digit5 == nil) {
digit5 = 0;
} elsif (digit6 == nil) {
digit6 = 0;
}


var num1 = digit1 * 100000;
var num2 = digit2 * 10000;
var num3 = digit3 * 1000;
var num4 = digit4 * 100;
var num5 = digit5 * 10;
var num6 = digit6 * 1;

var numfinal = num1 + num2 + num3 + num4 + num5 + num6;
print(numfinal);

setprop("instrumentation/comm[1]/frequencies/standby-mhz", numfinal / 1000);
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
setprop("instrumentation/frontcontrols/digit5", 0);
setprop("instrumentation/frontcontrols/digit6", 0);

# Reset the system

digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;

}

# Add to datalink

var addtodlink = func{
#digit1 = 1;
#digit2 = 2;
#digit3 = 3;
#digit4 = 6;
#digit5 = 5;
#digit6 = 4;
# nil Detection
if (digit1 == nil) {
digit1 = 0;
} elsif (digit2 == nil) {
digit2 = 0;
} elsif (digit3 == nil) {
digit3 = 0;
} elsif (digit4 == nil) {
digit4 = 0;
}
var num1 = digit1 * 1000;
var num2 = digit2 * 100;
var num3 = digit3 * 10;
var num4 = digit4 * 1;
var numfinal = num1 + num2 + num3 + num4;
print(numfinal);
setprop("instrumentation/datalink/channel", numfinal);
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
# Reset the system
digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;
}

var setbingo = func{
#digit1 = 1;
#digit2 = 2;
#digit3 = 3;
#digit4 = 6;
#digit5 = 5;
#digit6 = 4;
# nil Detection
if (digit1 == nil) {
digit1 = 0;
} elsif (digit2 == nil) {
digit2 = 0;
setprop("f22/bingo",digit1);
} elsif (digit3 == nil) {
digit3 = 0;
var num1 = digit1 * 10;
var num2 = digit2;
var ans = num1+num2;
setprop("f22/bingo",ans);
} elsif (digit4 == nil) {
digit4 = 0;
var num1 = digit1 * 100;
var num2 = digit2 * 10;
var num3 = digit3 * 1;
var ans = num1+num2+num3;
setprop("f22/bingo",ans);
} elsif (digit5 == nil) {
digit5 = 0;
var num1 = digit1 * 1000;
var num2 = digit2 * 100;
var num3 = digit3 * 10;
var num4 = digit4 * 1;
var ans = num1+num2+num3+num4;
setprop("f22/bingo",ans);
} elsif (digit6 == nil) {
digit6 = 0;
var num1 = digit1 * 10000;
var num2 = digit2 * 1000;
var num3 = digit3 * 100;
var num4 = digit4 * 10;
var num5 = digit5 * 1;
var ans = num1+num2+num3+num4+num5;
setprop("f22/bingo",ans);
}
else {
  # all numbers not nil
# SUPER SMART!
var num1 = digit1 * 100000;
var num2 = digit2 * 10000;
var num3 = digit3 * 1000;
var num4 = digit4 * 100;
var num5 = digit5 * 10;
var num6 = digit6 * 1;
var numfinal = num1 + num2 + num3 + num4 + num5 + num6;
print(numfinal);
setprop("f22/bingo", numfinal); # who would ever need a bingo that high? lol
}
setprop("instrumentation/frontcontrols/digit1", 0);
setprop("instrumentation/frontcontrols/digit2", 0);
setprop("instrumentation/frontcontrols/digit3", 0);
setprop("instrumentation/frontcontrols/digit4", 0);
setprop("instrumentation/frontcontrols/digit5", 0);
setprop("instrumentation/frontcontrols/digit6", 0);
# Reset the system
digit1 = nil;
digit2 = nil;
digit3 = nil;
digit4 = nil;
digit5 = nil;
digit6 = nil;
}



# Swap functions
var swapc1 = func{
setprop("instrumentation/frontcontrols/c1a", getprop("instrumentation/comm[0]/frequencies/selected-mhz"));
setprop("instrumentation/frontcontrols/c1b", getprop("instrumentation/comm[0]/frequencies/standby-mhz"));
var stdby = getprop("instrumentation/frontcontrols/c1b");
var active = getprop("instrumentation/frontcontrols/c1a");
setprop("instrumentation/comm[0]/frequencies/selected-mhz", stdby);
setprop("instrumentation/comm[0]/frequencies/standby-mhz", active);
}

var swapc2 = func{
setprop("instrumentation/frontcontrols/c2a", getprop("instrumentation/comm[1]/frequencies/selected-mhz"));
setprop("instrumentation/frontcontrols/c2b", getprop("instrumentation/comm[1]/frequencies/standby-mhz"));
var stdby = getprop("instrumentation/frontcontrols/c2b");
var active = getprop("instrumentation/frontcontrols/c2a");
setprop("instrumentation/comm[1]/frequencies/selected-mhz", stdby);
setprop("instrumentation/comm[1]/frequencies/standby-mhz", active);
}

# MFD Modes system modes


var aamode = func{
  setprop("systems/MFD/modemfdc", 2); # Radar
  setprop("systems/MFD/modemfdl", 1); # SMS
  setprop("systems/MFD/modemfdr", 5); # RWR
  setprop("systems/MFD/modemfdll", 1); # MSL
}

var agmode = func{
  setprop("systems/MFD/modemfdc", 2); # Radar
  setprop("systems/MFD/modemfdl", 3); # GPS/WEP
  setprop("systems/MFD/modemfdr", 10); # SIT
  setprop("systems/MFD/modemfdll", 1); # MSL
}


var nav = func{
  setprop("systems/MFD/modemfdc", 7); # ENG
  setprop("systems/MFD/modemfdl", 4); # FLT
  setprop("systems/MFD/modemfdr", 6); # FUEL
  setprop("systems/MFD/modemfdll", 5); # RWR
}


var changefcs = func{
    # cycle fcs modes after second press and on
    var fcsmode = getprop("f22/fcsmode");
    if (fcsmode == 3) {
      setprop("f22/fcsmode",0);
    } else {
      setprop("f22/fcsmode",fcsmode+1);
    }
}

# Cool datalink stuff
var datapoint = {
	lon: 0,
	lat: 0,
	alt: 0,
	new: func {
		var n = {parents: [datapoint]};
		return n;
	},
};
var sending = nil;
var data = nil;
setprop("instrumentation/datalink/data",1); 
var clearsend = func {
    print("dlink stopped");
    print("Datalink Sent complete!");
    setprop("controls/wep/infoc","DATALINK TRANSMISSION COMPLETE");
    sending = nil;
    timer_send.stop();
    clear_timer.stop();
}

var clearsendlong = func {
    print("dlink stopped");
    print("Datalink Sent! (long)");
    sending = nil;
    data = nil;
    timer_send.stop();
    setprop("instrumentation/datalink/data",0); 
    clear_timer_long.stop();
}

var linksendpoint = func {
	datalink.send_data({"point": sending});
}


timer_send = maketimer(0.1, linksendpoint);
clear_timer = maketimer(7, clearsend);
clear_timer_long = maketimer(10, clearsendlong);
# Datalink functions
# some inspired by f-16

var coordclick = func() {
    var lat = getprop("sim/input/click/latitude-deg");
    var lon = getprop("sim/input/click/longitude-deg");
    var h = geo.elevation(getprop("sim/input/click/latitude-deg"),getprop("sim/input/click/longitude-deg"));
    send(coordsetup(lat,lon,h));
    create_stpt(coordsetup(lat,lon,h));
}

var coordsetup = func(lat,lon,alt) {
    var coord = geo.Coord.new();
    var gndelev = alt*FT2M;
    #print("coord: lat:" ~ lat);
    #print("coord: lon:" ~ lon);
    #print("coord: alt:" ~ alt);
    if (gndelev <= 0) {
        gndelev = geo.elevation(lat, lon);
       if (gndelev != nil){
            print("gndelev: " ~ gndelev);
        }
       if (gndelev == nil){
            # oh no. Terrain is not visible here.
            gndelev = 0;
        }
    }
    #print(gndelev);
    coord.set_latlon(lat, lon, gndelev);
    return coord;
}

# Sender

var send = func(coord){ # Unless given, coord is nil
	if (coord != nil and sending == nil) {
        sending = coord;
        print("Datalink Sending!");
        setprop("controls/wep/infoc","SENDING MAINCOORD OVER DATALINK");
        timer_send.start();
        clear_timer.start();
    }
}   

var checkcallsign = func(callsign) {
  # Check if a callsign is our friend
  var data = datalink.get_data(callsign);
  if (data != nil){
      var result = data.on_link();
  } else {
    result = 0;
  }
  if (result == nil){result = 0;}
  if (result != 0) {
    return 1;
  } else {
    return 0;
  }
}

var data = nil;
var sending = nil;

# Datalink RECIVE
var dlink_loop = func {
  if (getprop("instrumentation/datalink/data") != 0) return;
  total = misc.searchsize();
  for(var i = 0; i < total; i += 1) {
  var reccall = getprop("ai/models/multiplayer[" ~ i ~ "]/callsign");
# if these guys on dl...
    if (1 == 1) {
      data = datalink.get_data(reccall); # get our data
      if (data != nil and data.on_link()) {
        #screen.log.write("Processing Datalink Information...");
        var p = data.point();
        if (p != nil) {
          sending = nil;
          var lat = p.lat();
          var lon = p.lon();
          var alt = p.alt()*M2FT;
          # Record the new datalink
          setprop("controls/radar/datarec/lat", lat);   
          setprop("controls/radar/datarec/lon", lon);
          setprop("controls/radar/datarec/alt", alt);
          print("A datalink coordnite is being sent over to us from " ~ reccall);
          screen.log.write("Datalink Steerpoint: " ~ reccall ~ "!",1,1,0);
          #stpt.createnew(lat,lon,alt); Old method
          var stptcoord = coordsetup(lat, lon, alt);
          create_stpt(stptcoord);
          setprop("instrumentation/datalink/lastcallsign", reccall);
          setprop("instrumentation/datalink/data",1);          
          clear_timer_long.start();
          return;
        }
      }
    }
  }
}
# For PRF
var dlink_loopcontacts = func {
  #print("testing contacts...");
  if (getprop("instrumentation/datalink/data") != 0) return;
  total = misc.searchsize();
  var enct = 0;
  for(var i = 0; i < total; i += 1) {
    var mpid = i;
    var chkcallsign = getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign");
    var data = datalink.get_data(chkcallsign);
    if (data != nil){
      if (data.tracked() != nil) {
        var result = data.tracked(); # Is this boi being locked up? lol
      }
    } else {
      result = 0;
    }
    if (result == nil){result = 0;}
    if (result != 0) {
      setprop("controls/PRF/contact[" ~ enct ~ "]/istracked",1);
      var alt = getprop("position/altitude-ft");
      var lat = getprop("position/latitude-deg");
      var lon = getprop("position/longitude-deg");
      var cs = getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign");
      var falt = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/altitude-ft");
      var flat = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/latitude-deg");
      var flon = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/longitude-deg");
      var fhdg = getprop("ai/models/multiplayer[" ~ mpid ~ "]/orientation/true-heading-deg");
      var oc = geo.aircraft_position();
      var tc = geo.Coord.new();
      tc.set_latlon(flat, flon, falt);  
      var rawdistance = oc.distance_to(tc);
      var headingtrue = oc.course_to(tc);
      var leftrightnorm = headingtrue - getprop("/orientation/heading-deg"); 
      var scaledrange = rawdistance * M2NM;
      scaledrange = scaledrange / getprop("controls/PRF/range");
      setprop("controls/PRF/contact[" ~ enct ~ "]/range",rawdistance * M2NM);
      setprop("controls/PRF/contact[" ~ enct ~ "]/scaledrange",scaledrange);
      setprop("controls/PRF/contact[" ~ enct ~ "]/heading",headingtrue);
      setprop("controls/PRF/contact[" ~ enct ~ "]/orientation",fhdg);
      setprop("controls/PRF/contact[" ~ enct ~ "]/lrnorm",leftrightnorm);
      setprop("controls/PRF/contact[" ~ enct ~ "]/callsign",getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign"));
      setprop("controls/PRF/contact[" ~ enct ~ "]/alt",getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/altitude-ft")); # 1 for 1,000 10 for 10,000 and so on
    } else {
      setprop("controls/PRF/contact[" ~ enct ~ "]/istracked",0);
    }
    enct = enct + 1;
  }
}


var dlink_loopfriends = func {
  frndct = 0;
  if (getprop("instrumentation/datalink/data") != 0) return;
  total = misc.searchsize();
  for(var i = 0; i < total; i += 1) {
    var mpid = i;
    var chkcallsign = getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign");
    #print("Checking if friendly: "~chkcallsign);
    var data = datalink.get_data(chkcallsign);
    if (data != nil){
        var result = data.on_link();
    } else {
      #print("Not locked");
      result = 0;
    }
    if (result == nil){result = 0;}
    if (result != 0) {
      setprop("controls/PRF/friend[" ~ frndct ~ "]/istracked",1);
      var alt = getprop("position/altitude-ft");
      var lat = getprop("position/latitude-deg");
      var lon = getprop("position/longitude-deg");
      var cs = getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign");
      var falt = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/altitude-ft");
      var flat = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/latitude-deg");
      var flon = getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/longitude-deg");
      var fhdg = getprop("ai/models/multiplayer[" ~ mpid ~ "]/orientation/true-heading-deg");
      var oc = geo.aircraft_position();
      var tc = geo.Coord.new();
      tc.set_latlon(flat, flon, falt);  
      var rawdistance = oc.distance_to(tc);
      var headingtrue = oc.course_to(tc);
      var leftrightnorm = headingtrue - getprop("/orientation/heading-deg"); 
      var scaledrange = rawdistance * M2NM;
      scaledrange = scaledrange / getprop("controls/PRF/range");
      setprop("controls/PRF/friend[" ~ frndct ~ "]/range",rawdistance * M2NM);
      setprop("controls/PRF/friend[" ~ frndct ~ "]/scaledrange",scaledrange);
      setprop("controls/PRF/friend[" ~ frndct ~ "]/heading",headingtrue);
      setprop("controls/PRF/friend[" ~ frndct ~ "]/orientation",fhdg);
      setprop("controls/PRF/friend[" ~ frndct ~ "]/lrnorm",leftrightnorm);
      setprop("controls/PRF/friend[" ~ frndct ~ "]/callsign",getprop("ai/models/multiplayer[" ~ mpid ~ "]/callsign"));
      setprop("controls/PRF/friend[" ~ frndct ~ "]/alt",getprop("ai/models/multiplayer[" ~ mpid ~ "]/position/altitude-ft")); # 1 for 1,000 10 for 10,000 and so on
    } else {
      setprop("controls/PRF/friend[" ~ frndct ~ "]/istracked",0);
    }
    frndct = frndct + 1;
  }
}


# Sam threats
# init
setprop("controls/PRF/circles/ammount",0);
# test circle

# Properties that can be changed
setprop("controls/PRF/circles/circle[0]/name","unused circle debug only");
setprop("controls/PRF/circles/circle[0]/alt-meters",0);
setprop("controls/PRF/circles/circle[0]/lat",0.1);
setprop("controls/PRF/circles/circle[0]/lon",0.1);
setprop("controls/PRF/circles/circle[0]/color","255,0,0"); # Potentional to crash F-22 Avionics if the color property is invalidly set. So we will not make sending sam circle threats possible.
setprop("controls/PRF/circles/circle[0]/radius-nm",0.1); # Radius of the threat circle (In nautical miles)
# Properties that cant be changed / are computed
setprop("controls/PRF/circles/circle[0]/compute/range-ep",0.1); # Range from epicenter of circle (In nautical miles)
setprop("controls/PRF/circles/circle[0]/compute/ep-heading-true",0.1); # Heading (true) towards epicenter of circle
setprop("controls/PRF/circles/circle[0]/compute/edge-range",0.1); # Range from closest point on circle to us
setprop("controls/PRF/circles/circle[0]/compute/edge-heading-true",0.1); # Heading (true) towards closest point on circle to us
setprop("controls/PRF/circles/circle[0]/compute/edge-lat",0.1); # latitude of closest point on circle to us
setprop("controls/PRF/circles/circle[0]/compute/edge-lon",0.1); # longitude of closest point on circle to us

var test_circle = func() {
  setprop("controls/PRF/circles/circle[1]/name","TXKF01");
  setprop("controls/PRF/circles/circle[1]/alt-meters",0);
  setprop("controls/PRF/circles/circle[1]/lat",32.361390);
  setprop("controls/PRF/circles/circle[1]/lon",-64.663269);
  setprop("controls/PRF/circles/circle[1]/color","255,0,0"); # Potentional to crash F-22 Avionics if the colo
  setprop("controls/PRF/circles/circle[1]/radius-nm",1); # Radius of the threat circle (In nautical miles)
  setprop("controls/PRF/circles/ammount",1); # Radius of the threat circle (In nautical miles)
}
var test_circlephto = func() {
  setprop("controls/PRF/circles/circle[1]/name","TXKF01");
  setprop("controls/PRF/circles/circle[1]/alt-meters",0);
  setprop("controls/PRF/circles/circle[1]/lat",19.71113);
  setprop("controls/PRF/circles/circle[1]/lon",-155.013657);
  setprop("controls/PRF/circles/circle[1]/color","255,0,0"); # Potentional to crash F-22 Avionics if the colo
  setprop("controls/PRF/circles/circle[1]/radius-nm",5); # Radius of the threat circle (In nautical miles)
}



var samthreats_loop = func() {
  var list = props.globals.getNode("/controls/PRF/circles/").getChildren("circle");
  var total = size(list);
  var mpid = 0;
  var circles = getprop("/controls/PRF/circles/ammount");
  if (circles != 0) {
    for(var i = 1; i < (circles + 1); i += 1) {
      # Position of raptor
      var ourlat = getprop("position/latitude-deg");
      var ourlon = getprop("position/longitude-deg");
      var ouralt = getprop("position/altitude-ft");
      # Independant Variable side
      var name = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/name");
      var lat = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/lat");
      var lon = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/lon");
      var alt = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/alt-meters"); if (alt == nil){var alt = 0;} # Note: can be 0
      var color = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/color");
      var radius = getprop("/controls/PRF/circles/circle[" ~ i ~ "]/radius-nm");
      # Computational side
      # Dont use coordsetup(); to be customizeable on DTC end / other computational end (if missile.nas or radar2.nas was targeting it)
      var oc = coordsetup(ourlat, ourlon, ouralt);
      var tc = coordsetup(lat, lon, alt * M2FT); 
      var tcedit = geo.Coord.new();
      oc.set_latlon(ourlat, ourlon, ouralt);
      tc.set_latlon(lat, lon, alt);
      var epicenterdistm = oc.distance_to(tc);
      var epicenterdist = oc.distance_to(tc) * M2NM;
      var epicenterhead = oc.course_to(tc);
      var leftrightnorm = epicenterhead - getprop("/orientation/heading-deg"); 
      # Update ep distance
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/range-ep",epicenterdist);
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/lrnorm",leftrightnorm);
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/ep-heading-true",epicenterhead);
      # Get distance from the edge of the circle
      # Since it is a circle, from the epicenter, if we apply the opposite heading from us, and apply a distance of the radius
      # we can determine the cloesest "edge" of the circle, and if we are inside the circle xd
      tcedit.set_latlon(lat, lon, alt);
      var headingaway = f22.oppfunc(epicenterhead); # This the heading to US from the circle epicenter
      # Move the second coord to the edge of the circle
      tcedit.apply_course_distance(headingaway, radius * NM2M);
      # Now get information
      var edgehead = oc.course_to(tcedit);
      var edgedistm = oc.distance_to(tcedit);
      var edgedist = oc.distance_to(tcedit) * M2NM;
      var edgelat = tcedit.lat();
      var edgelon = tcedit.lon();
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/edge-range",edgedist);
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/edge-heading-true",edgehead);
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/edge-lat",edgelat);
      setprop("controls/PRF/circles/circle[" ~ i ~ "]/compute/edge-lon",edgelon);
    }
  }    
}


# Steerpoints (STPT)
# Demonstration
setprop("controls/PRF/stpt/ammount",0);
setprop("controls/PRF/stpt/stpt[0]/name","test");
setprop("controls/PRF/stpt/stpt[0]/lat",0.1);
setprop("controls/PRF/stpt/stpt[0]/lon",0.1);
setprop("controls/PRF/stpt/stpt[0]/alt-ft",0);
setprop("controls/PRF/stpt/stpt[0]/color","255,255,255");



var steerpoints_loop = func() {
  var list = props.globals.getNode("/controls/PRF/stpt/").getChildren("stpt");
  var total = size(list);
  var mpid = 0;
  var stpts = getprop("/controls/PRF/stpt/ammount");
  if (stpts != 0) {
    for(var i = 1; i < (stpts + 1); i += 1) {
      # Position of our raptor
      var ourlat = getprop("position/latitude-deg");
      var ourlon = getprop("position/longitude-deg");
      var ouralt = getprop("position/altitude-ft");
      # Independant Variable side
      var name =   getprop("/controls/PRF/stpt/stpt[" ~ i ~ "]/name");
      var lat =    getprop("/controls/PRF/stpt/stpt[" ~ i ~ "]/lat");
      var lon =    getprop("/controls/PRF/stpt/stpt[" ~ i ~ "]/lon");
      var alt =    getprop("/controls/PRF/stpt/stpt[" ~ i ~ "]/alt-ft"); if (alt == nil){var alt = 0;} # Note: can be 0
      var color =  getprop("/controls/PRF/stpt/stpt[" ~ i ~ "]/color");
      # Computational side
      var oc = coordsetup(ourlat, ourlon, ouralt);
      var stpt = coordsetup(lat, lon, alt);
      # tc.set_latlon(lat, lon, alt);
      var stptdistm = oc.distance_to(stpt);
      var stptdist = oc.distance_to(stpt) * M2NM;
      var stpthead = oc.course_to(stpt);
      var leftrightnorm = stpthead - getprop("/orientation/heading-deg"); 
      # Update computational information xd
      setprop("controls/PRF/stpt/stpt[" ~ i ~ "]/compute/range",stptdist);
      setprop("controls/PRF/stpt/stpt[" ~ i ~ "]/compute/lrnorm",leftrightnorm);
      setprop("controls/PRF/stpt/stpt[" ~ i ~ "]/compute/heading-true",stpthead);
    }
  }    
}

setprop("controls/PRF/samhunt/victims",0);

var samhunt = func() {
  # Automatic sam finder / populator
  # Uses the rwr to try and hunt out some SAM's. 
  # Eventually it will pin point its exact location
}



setprop("instrumentation/datalink/lastcallsign", "No Data");

var dlnk_timer = maketimer(3.5, dlink_loop);
var dlnk_timercontact = maketimer(0.1, dlink_loopcontacts);
var dlnk_timerfriends = maketimer(0.1, dlink_loopfriends);
var circle_timer = maketimer(0.1, samthreats_loop);
var stpt_timer = maketimer(0.1, steerpoints_loop);
dlnk_timer.start();
dlnk_timercontact.start();
dlnk_timerfriends.start();
circle_timer.start();
stpt_timer.start();
setprop("instrumentation/datalink/data",0); # Enable Recording   