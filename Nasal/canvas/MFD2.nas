print("Loading Center Canvas MFD...");

# 
# Canvas MFD System for The F-22A Raptor (Center)
#

# Copyright (c) Phoenix, Backdoor Interactive, 2026
# This code is "Ae" compatible.

mfdval = "/systems/MFD/modemfdc";

var dc = func(group, cx, cy, r, col) {
    var circle = group.createChild("path")
        .set("stroke", col)
        .moveTo(cx - r, cy)
        .arcSmallCWTo(r, r, 0, cx + r, cy)
        .arcSmallCWTo(r, r, 0, cx - r, cy);
    return circle;
}
var dc_nogroup = func(circle, cx, cy, r, col) {
    circle.set("stroke", col)
        .moveTo(cx - r, cy)
        .arcSmallCWTo(r, r, 0, cx + r, cy)
        .arcSmallCWTo(r, r, 0, cx - r, cy);
    return circle;
}

var ae = canvas.new({
  "name": "Center-MFD",   # The name is optional but allow for easier identification
  "size": [1024, 1024],   # Size of the underlying texture (should be a power of 2, required) [Resolution]
  "view": [1024, 1024],   # Virtual resolution (Defines the coordinate system of the canvas [Dimensions]
                        # which will be stretched the size of the texture, required)
  "mipmapping": 1       # Enable mipmapping (optional)
});
var placements = {"mfd" : ae};

placements.mfd.addPlacement({"node": "centermfd"});
var mfd = placements.mfd;

var showmfd = func(screen='mfd') {
    if(getprop("sim/instrument-options/canvas-popup-enable"))
    {
        # The optional second arguments enables creating a window decoration
        var dlg = canvas.Window.new([400, 400], "dialog");
        dlg.setCanvas( placements[screen] );
    }
}
mfd.setColorBackground(0.00784, 0.00784, 0.0823);

var root = mfd.createGroup();
var tlg = root.createChild("group", "tlg"); # This will be the main group to apply effects to the entire screen (768x1024)
tlg.setScale(1.3333333333333,1); # Convert 768x1024 to 1024x1024

# Images
var MAIN = tlg.createChild("group", "ae");
MAIN.setScale(0.9,(math.pi -2) / 0.9);
MAIN.setTranslation(0,260);

var WEAPONS = tlg.createChild("group", "ae");
WEAPONS.setScale(0.9,(math.pi -2) / 0.9);
WEAPONS.setTranslation(0,260);
WEAPONS.setVisible(0);

var raptorlogopath = "Aircraft/F-22/Models/Interior/Instruments/MFD/enav/system.png";
var raptorlogo = MAIN.createChild("image")
       .setFile(raptorlogopath)
       .setTranslation(0,0)
       .setSize(900,450);

var path9x = "Aircraft/F-22/Models/Interior/Instruments/MFD/wepoutlines/aim-9x_outline.png";
var sidewinder = WEAPONS.createChild("image")
       .setFile(path9x)
       .setTranslation(460,-25)
       .setSize(300,225); # 450, 225
var path120 = "Aircraft/F-22/Models/Interior/Instruments/MFD/wepoutlines/aim-120_outline.png";
var amraam = WEAPONS.createChild("image")
       .setFile(path120)
       .setTranslation(400,-25)
       .setSize(400,225);

var path260 = "Aircraft/F-22/Models/Interior/Instruments/MFD/wepoutlines/aim-260_outline.png";
var jatm = WEAPONS.createChild("image")
       .setFile(path260)
       .setTranslation(400,-25)
       .setSize(400,225);

var pathgbu = "Aircraft/F-22/Models/Interior/Instruments/MFD/wepoutlines/gbu-39-wings-extended_outline.png";
var sdb = WEAPONS.createChild("image")
       .setFile(pathgbu)
       .setTranslation(460,-25)
       .setSize(300,225); # 450, 225
var pathjdam = "Aircraft/F-22/Models/Interior/Instruments/MFD/wepoutlines/JDAM_outline.png";
var jdam = WEAPONS.createChild("image")
       .setFile(pathjdam)
       .setTranslation(420,-25)
       .setSize(325,225); # 450, 225
jatm.setVisible(0);
sidewinder.setVisible(0);
amraam.setVisible(0);
sdb.setVisible(0);
jdam.setVisible(0);
var lables = tlg.createChild("group", "ae");
  # FCR
var FCR = tlg.createChild("group", "ae");
var FCRMAIN = mfd.createGroup(); # 1024x1024 group 
  # SMS
var SMS = tlg.createChild("group", "ae");
  # RWR
var RWR = tlg.createChild("group", "ae");
RWR.setScale(0.9,(math.pi -2) / 0.9);
RWR.setTranslation(37.5,160);
var FLT = tlg.createChild("group", "ae");
var FUEL = tlg.createChild("group", "ae");
var FUELTEXT = mfd.createGroup();
var FUELREM = FUELTEXT.createChild("text", "f2")
       .setTranslation(700, 210)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("TOTAL: 99999lbs");
var FUELBG = FUELTEXT.createChild("text", "f2")
       .setTranslation(700, 240)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("BINGO: 99999lbs");
var F2 = FUELTEXT.createChild("text", "f2")
       .setTranslation(435, 380)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("F-2 9999lbs");
var F1B = FUELTEXT.createChild("text", "f2")
       .setTranslation(435, 270)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("F-1B 9999lbs");
var F1A = FUELTEXT.createChild("text", "f2")
       .setTranslation(435, 160)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("F-1A 9999lbs");
var A1L = FUELTEXT.createChild("text", "f2")
       .setTranslation(425, 480)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999");
var A1R = FUELTEXT.createChild("text", "f2")
       .setTranslation(520, 480)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999");
var A3R = FUELTEXT.createChild("text", "f2")
       .setTranslation(580, 820)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999lbs");
var A3L = FUELTEXT.createChild("text", "f2")
       .setTranslation(370, 820)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999lbs");
var A2L = FUELTEXT.createChild("text", "f2")
       .setTranslation(270, 610)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999lbs");
var A2R = FUELTEXT.createChild("text", "f2")
       .setTranslation(660, 610)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("9999lbs");
FUEL.setScale(1,(math.pi -2.0) / 0.6);
FUEL.setTranslation(-75,120);
var WEP = mfd.createGroup();
var gp = WEP.createChild("text", "gps")
       .setTranslation(150, 200)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("WEAPON AND GPS TARGET CONFIGURATION");
var gpa = WEP.createChild("text", "gps")
       .setTranslation(150, 250)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("MAIN COORD:");
var gplat = WEP.createChild("text", "gps")
       .setTranslation(150, 300)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("lat: 99.999999");
var gplon = WEP.createChild("text", "gps")
       .setTranslation(150, 350)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("lon: 99.999999");
var gpalt = WEP.createChild("text", "gps")
       .setTranslation(150, 400)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("alt: 99.999999");
var gpinfoa = WEP.createChild("text", "gps")
       .setTranslation(150, 500)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("INFO A");
var gpinfob = WEP.createChild("text", "gps")
       .setTranslation(150, 550)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("INFO B");
var gpinfoc = WEP.createChild("text", "gps")
       .setTranslation(150, 600)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("INFO C");
var fuelpath = "Aircraft/F-22/Models/Interior/Instruments/MFD/Fuel_page.png";
var fuellogo = FUEL.createChild("image")
       .setFile(fuelpath)
       .setTranslation(0,0)
       .setSize(900,450);
var flp = FLT.createChild("text", "flp")
       .setTranslation(505, 240)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("FLAPS: 0");
var fcs = FLT.createChild("text", "fcs")
       .setTranslation(315, 240)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("FCS: NAV");
var aoa = FLT.createChild("text", "aoa")
       .setTranslation(125, 240)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("AOA: -180");
var gload = FLT.createChild("text", "aoa")
       .setTranslation(125, 280)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("G: 9.27");
  # ENG
var ENG = tlg.createChild("group", "ae");
var fpv = ENG.createChild("group", "FPV");
# (xRadius,yRadius,0,xEnd,yEnd)
fpv.createChild("path") # RPM ENG1
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(275, 185)
       .arcLargeCW(45, 60, 0,  -45, 60);
fpv.createChild("path") # RPM ENG2
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(475, 185)
       .arcLargeCW(45, 60, 0,  -45, 60);

fpv.createChild("path") # EGT ENG1
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(275, 385)
       .arcLargeCW(45, 60, 0,  -45, 60);

fpv.createChild("path") # EGT ENG2
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(475, 385)
       .arcLargeCW(45, 60, 0,  -45, 60);

fpv.createChild("path") # OIL ENG1
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(275*2, 585*2)
       .arcLargeCW(45, 60, 0,  -45, 60)
       .setScale(0.5);

fpv.createChild("path") # OIL ENG2
       .setStrokeLineWidth(4)
       .set("stroke", "rgba(0,255,0,1)")
       .moveTo(475*2, 585*2)
       .arcLargeCW(45, 60, 0,  -45, 60)
       .setScale(0.5);
# engine text 
var eng1 = ENG.createChild("text", "engine")
       .setTranslation(345, 240)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("RPM");
var eng2 = ENG.createChild("text", "engine")
       .setTranslation(345, 440)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("EGT F");
var eng3 = ENG.createChild("text", "engine")
       .setTranslation(345, 620)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,1)             
       .setText("OIL PSI");
var ENGPT = mfd.createGroup(); # 1024x1024 group
ENGPT.setVisible(0);
# Pointer thingies
var pt1 = ENGPT.createChild("path");
var pt2 = ENGPT.createChild("path");
var pt3 = ENGPT.createChild("path");
var pt4 = ENGPT.createChild("path");
# 275 og
pt1.moveTo(369, 186) # RPM1
       .lineTo(369, 245) # right cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 4.3333)
       .setCenter(369,245);
pt2.moveTo(635, 186) # RPM2
       .lineTo(635, 245) # right cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 4.3333)
       .setCenter(635,245);
pt3.moveTo(369, 386) # EGT1
       .lineTo(369, 445) # right cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 4.3333)
       .setCenter(369,445);
pt4.moveTo(635, 386) # EGT2
       .lineTo(635, 445) # right cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 4.3333)
       .setCenter(635,445);


var rpm1 = ENG.createChild("text", "engine")
       .setTranslation(225, 205)#(275, 185)     
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(22, 1.2)        
       .setColor(0,1,1)             
       .setText("100.0");
var rpm2 = ENG.createChild("text", "engine")
       .setTranslation(425, 205)#(475, 185) 
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(22, 1.2)        
       .setColor(0,1,1)             
       .setText("100.0");
var egt1 = ENG.createChild("text", "engine")
       .setTranslation(225, 405)#((275, 385)) 
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(22, 1.2)        
       .setColor(0,1,1)             
       .setText("9999");
var egt2 = ENG.createChild("text", "engine")
       .setTranslation(425, 405)#(475, 385) 
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(22, 1.2)        
       .setColor(0,1,1)             
       .setText("9999");
# SMS stuff
var wepname = SMS.createChild("text", "wepname")
       .setTranslation(375, 600)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(36, 1.2)        
       .setColor(0,1,1)             
       .setText("Select a weapon");
var wepnameinfoa = SMS.createChild("text", "wepname")
       .setTranslation(275, 700)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(36, 1.2)        
       .setColor(0,1,1)             
       .setText("Maximum Range: 48 NM");
var wepnameinfob = SMS.createChild("text", "wepname")
       .setTranslation(275, 800)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(36, 1.2)        
       .setColor(0,1,1)             
       .setText("Status: Searching...");
var wepnameinfoc = SMS.createChild("text", "wepname")
       .setTranslation(275, 900)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(36, 1.2)        
       .setColor(0,1,1)             
       .setText("Munitions Remaining: 6");

var chaff = SMS.createChild("text", "chaff")
       .setTranslation(160, 275)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");
var flare = SMS.createChild("text", "flare")
       .setTranslation(510, 275)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");
var prgm = SMS.createChild("text", "prgm")
       .setTranslation(210, 755)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");
var prgmname = SMS.createChild("text", "prgmname")
       .setTranslation(210, 845)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs1 = SMS.createChild("text", "cs")
       .setTranslation(180, 375)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs2 = SMS.createChild("text", "cs")
       .setTranslation(180, 405)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs3 = SMS.createChild("text", "cs")
       .setTranslation(180, 435)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs4 = SMS.createChild("text", "cs")
       .setTranslation(180, 465)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs5 = SMS.createChild("text", "cs")
       .setTranslation(480, 375)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs6 = SMS.createChild("text", "cs")
       .setTranslation(480, 405)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs7 = SMS.createChild("text", "cs")
       .setTranslation(480, 435)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var cs8 = SMS.createChild("text", "cs")
       .setTranslation(480, 465)    
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");

var FCRCursor = tlg.createChild("group", "ae");
var pathA = FCR.createChild("path");
var horizrad = FCR.createChild("path");
horizrad.moveTo(375, 965)  # left bound
       .lineTo(375,975)
       .set("stroke", "#00FFFF") 
       .set("stroke-width", 6);

       
var adi = FCR.createChild("path");
var cursor = FCR.createChild("path");

var radarcallsign = FCR.createChild("text", "rad")
       .setTranslation(545, 805)
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");    
var lockedrange = FCR.createChild("text", "radae")
       .setTranslation(545, 835) 
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("");    
var lockedplane = FCR.createChild("text", "radaeae")
       .setTranslation(545, 865) 
       .setAlignment("left-center") 
       .setFont("B612/B612-Bold.ttf") 
       .setFontSize(28, 1.2)        
       .setColor(0,1,0)             
       .setText("APG-77 v342");    
# fcr blippies



var blip1 = FCR.createChild("path");var spblip1 = FCRMAIN.createChild("path");
var blip2 = FCR.createChild("path");var spblip2 = FCRMAIN.createChild("path");
var blip3 = FCR.createChild("path");var spblip3 = FCRMAIN.createChild("path");
var blip4 = FCR.createChild("path");var spblip4 = FCRMAIN.createChild("path");
var blip5 = FCR.createChild("path");var spblip5 = FCRMAIN.createChild("path");
var blip6 = FCR.createChild("path");var spblip6 = FCRMAIN.createChild("path");
var blip7 = FCR.createChild("path");var spblip7 = FCRMAIN.createChild("path");
var blip8 = FCR.createChild("path");var spblip8 = FCRMAIN.createChild("path");
var blip9 = FCR.createChild("path");var spblip9 = FCRMAIN.createChild("path");
var blip10 = FCR.createChild("path");var spblip10 = FCRMAIN.createChild("path");
var blip11 = FCR.createChild("path");var spblip11 = FCRMAIN.createChild("path");
var blip12 = FCR.createChild("path");var spblip12 = FCRMAIN.createChild("path");
var blip13 = FCR.createChild("path");var spblip13 = FCRMAIN.createChild("path");
var blip14 = FCR.createChild("path");var spblip14 = FCRMAIN.createChild("path");
var blip15 = FCR.createChild("path");var spblip15 = FCRMAIN.createChild("path");
var blip16 = FCR.createChild("path");var spblip16 = FCRMAIN.createChild("path");
var blip17 = FCR.createChild("path");var spblip17 = FCRMAIN.createChild("path");
var blip18 = FCR.createChild("path");var spblip18 = FCRMAIN.createChild("path");
var blip19 = FCR.createChild("path");var spblip19 = FCRMAIN.createChild("path");
var blip20 = FCR.createChild("path");var spblip20 = FCRMAIN.createChild("path");

var bliparray = [blip1,blip2,blip3,blip4,blip5,blip6,blip7,blip8,blip9,blip10,blip11,blip12,blip13,blip14,blip15,blip16,blip17,blip18,blip19,blip20]; # really bad, but untill i learn a better way, this works xdd
var spbliparray = [spblip1,spblip2,spblip3,spblip4,spblip5,spblip6,spblip7,spblip8,spblip9,spblip10,spblip11,spblip12,spblip13,spblip14,spblip15,spblip16,spblip17,spblip18,spblip19,spblip20]; # really bad, but untill i learn a better way, this works xdd

# render the blips early
for(var ae = 0; ae < 20; ae += 1) {
       bliparray[ae].moveTo(375, 580) #
              .lineTo(375, 590) # draw a teeny tiny dash on the screen
              .set("stroke", "#FFFFFF") 
              .set("stroke-width", 10);
       # now hide it
       bliparray[ae].setVisible(0);
}
for(var ae = 0; ae < 20; ae += 1) {
       spbliparray[ae].moveTo(512, 512) #
              .lineTo(512, 532) # draw vertical line
              .set("stroke", "rgba(255,255,0,1)") 
              .set("stroke-width", 3)
              .moveTo(512 - 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 + 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 - 10, 512);
       spbliparray[ae].setVisible(0);

}
# SIT
var SIT = mfd.createGroup(); # 1024x1024 group 
SIT.setScale(1,1);
SIT.setTranslation(0,0); # Full on adjustment
SIT.setVisible(0);
var raptoroutlinepath = "Aircraft/F-22/Models/Interior/Instruments/MFD/f-22_outline2.png";
var raptoroutline = SIT.createChild("image")
       .setFile(raptoroutlinepath)
       .setTranslation(496.5,512)
       .setSize(30,30);
var midrng = dc(SIT, 512, 512, 206, "rgba(0,100,200,1)") 
    .setStrokeLineWidth(3);
var maxrng = dc(SIT, 512, 512, 412, "rgba(0,100,200,1)") 
    .setStrokeLineWidth(3);

# SIT Blips
var dl1  = SIT.createChild("path");
var dl2  = SIT.createChild("path");
var dl3  = SIT.createChild("path");
var dl4  = SIT.createChild("path");
var dl5  = SIT.createChild("path");
var dl6  = SIT.createChild("path");
var dl7  = SIT.createChild("path");
var dl8  = SIT.createChild("path");
var dl9  = SIT.createChild("path");
var dl10 = SIT.createChild("path");
var dl11 = SIT.createChild("path");
var dl12 = SIT.createChild("path");
var dl13 = SIT.createChild("path");
var dl14 = SIT.createChild("path");
var dl15 = SIT.createChild("path");
var dl16 = SIT.createChild("path");
var dl17 = SIT.createChild("path");
var dl18 = SIT.createChild("path");
var dl19 = SIT.createChild("path");
var dl20 = SIT.createChild("path");
# bandys
var en1  = SIT.createChild("path");
var en2  = SIT.createChild("path");
var en3  = SIT.createChild("path");
var en4  = SIT.createChild("path");
var en5  = SIT.createChild("path");
var en6  = SIT.createChild("path");
var en7  = SIT.createChild("path");
var en8  = SIT.createChild("path");
var en9  = SIT.createChild("path");
var en10 = SIT.createChild("path");
var en11 = SIT.createChild("path");
var en12 = SIT.createChild("path");
var en13 = SIT.createChild("path");
var en14 = SIT.createChild("path");
var en15 = SIT.createChild("path");
var en16 = SIT.createChild("path");
var en17 = SIT.createChild("path");
var en18 = SIT.createChild("path");
var en19 = SIT.createChild("path");
var en20 = SIT.createChild("path");
# Up to 20 friends on datalink
var dlarray = [dl1,dl2,dl3,dl4,dl5,dl6,dl7,dl8,dl9,dl10,dl11,dl12,dl13,dl14,dl15,dl16,dl17,dl18,dl19,dl20];
var bdarray = [en1,en2,en3,en4,en5,en6,en7,en8,en9,en10,en11,en12,en13,en14,en15,en16,en17,en18,en19,en20];
var samarray = []; # To be appened to!
var samarrayname = []; # To be appened to!
var stptarray = []; # To be appened to!
var stptarrayname = []; # To be appened to!
# render the dls early
for(var ae = 0; ae < 20; ae += 1) {
       dlarray[ae].moveTo(512, 512) #
              .lineTo(512, 542) # draw vertical line
              .set("stroke", "rgba(0,255,0,1)") 
              .set("stroke-width", 3)
              .moveTo(512 - 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 + 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 - 10, 512)
              .close();
       # now hide it
      dlarray[ae].setVisible(0);
}
for(var ae = 0; ae < 20; ae += 1) {
       bdarray[ae].moveTo(512, 512) #
              .lineTo(512, 542) # draw vertical line
              .set("stroke", "rgba(255,0,0,1)") 
              .set("stroke-width", 3)
              .moveTo(512 - 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 + 10, 512)
              .arcSmallCWTo(10, 10, 0, 512 - 10, 512)
              .close();
       # now hide it
      bdarray[ae].setVisible(0);
}
var sitcursor = SIT.createChild("path");
# render SIT Cursor +
sitcursor.moveTo(512, 507)
       .lineTo(512, 497) # top line
       .set("stroke", "#FFFFFF") 
       .set("stroke-width", 3);
sitcursor.moveTo(512, 517)
       .lineTo(512, 527) # bottom line
       .set("stroke", "#FFFFFF") 
       .set("stroke-width", 3);
sitcursor.moveTo(507, 512)
       .lineTo(497, 512) # left line
       .set("stroke", "#FFFFFF") 
       .set("stroke-width", 3);
sitcursor.moveTo(517, 512)
       .lineTo(527, 512) # right line
       .set("stroke", "#FFFFFF") 
       .set("stroke-width", 3);


# render the radar cursor ||
cursor.moveTo(365, 605)
       .lineTo(365, 645) # left cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
cursor.moveTo(385, 605)
       .lineTo(385, 645) # right cursor barrier
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);


# Cursor limits:
# X=315 Y=355 This is the bottom right corner
# X=-315 Y=-355 This is the top right corner


# X= 50 to 700, so 650 units of movement for the cursor
# middle is 325
# Y= 210 to 960
# middle is
# Radar screen pattern
pathA.moveTo(50, 210)
       .lineTo(700,210) # horiz(650);
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
pathA.moveTo(50, 210)
       .lineTo(50,960)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
pathA.moveTo(700, 210)
       .lineTo(700,960)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
pathA.moveTo(50, 960)
       .lineTo(700,960)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
# That draws the square

# Now for range lines
# 4 Lines

#pathA.moveTo(50, 810)
#       .lineTo(700,810)
#       .set("stroke", "#00FF00") 
#       .set("stroke-width", 3);
#pathA.moveTo(50, 660)
#       .lineTo(700,660)
#       .set("stroke", "#00FF00") 
#       .set("stroke-width", 3);
#pathA.moveTo(50, 510)
#       .lineTo(700,510)
#       .set("stroke", "#00FF00") 
#       .set("stroke-width", 3);
#pathA.moveTo(50, 360) 
#       .lineTo(700,360)
#       .set("stroke", "#00FF00") 
#       .set("stroke-width", 3);


# 3 Lines
pathA.moveTo(50, 397.5) # 25% on Y
       .lineTo(700,397.5)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);


#pathA.moveTo(50, 585) # 50% on Y
#       .lineTo(700,585) 
#       .set("stroke", "#00FF00") 
#       .set("stroke-width", 3);


# Account for blanking point!

pathA.moveTo(50, 585) # +-60
       .lineTo(315,585) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);

pathA.moveTo(435, 585) # +-60
       .lineTo(700,585) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);


# Draw the attitude indicator

adi.moveTo(100, 585) 
       .lineTo(315,585) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
adi.moveTo(435, 585) 
       .lineTo(650,585) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
adi.moveTo(650, 585)
       .lineTo(650,605) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
adi.moveTo(100, 585) # Make the edge of them point down
       .lineTo(100,605) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);



pathA.moveTo(50, 772.5) # 75% on Y
       .lineTo(700,772.5) 
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
# Verticals

# Account for the blanking point!
pathA.moveTo(375, 210) # lower cross bound
       .lineTo(375, 525) # middle y is 585, go - 60 from middle
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);

pathA.moveTo(375, 645) # upper cross bound
       .lineTo(375, 960) # middle y is 585, go + 60 from middle
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);



pathA.moveTo(212.5, 210)  # left bound
       .lineTo(212.5,960)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);
pathA.moveTo(537.5, 210)  # right bound
       .lineTo(537.5,960)
       .set("stroke", "#00FF00") 
       .set("stroke-width", 3);

var radstb = FCR.createChild("text", "standby")
                .setTranslation(310, 440)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)         
                .setColor(0,1,0)              
                .setText("test");



# If 360 is 0nm -90 is full range
# 414 is center of screen

# Top Lables - left to right
var m1 = lables.createChild("text", "m1")
                .setTranslation(75, 999)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)  
                .setText("MODE");

var m2 = lables.createChild("text", "m2")
                .setTranslation(230, 999)    
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("SIT");

var m3 = lables.createChild("text", "m3")
                .setTranslation(355, 999)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)         
                .setColor(1,1,1)              
                .setText("MENU");

var m4 = lables.createChild("text", "m4")
                .setTranslation(510, 999)     
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf")
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("FLT");

var m5 = lables.createChild("text", "m5")
                .setTranslation(645, 999)    
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)     
                .setColor(0,1,0)            
                .setText("POWER");


# Left side lables - top to bottom
var l1 = lables.createChild("text", "l1")
                .setTranslation(35, 175)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("ENG");

var rng = lables.createChild("text", "rng")
                .setTranslation(55, 275)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("");

var l2 = lables.createChild("text", "l2")
                .setTranslation(35, 375)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("FUEL");
var l3 = lables.createChild("text", "l3")
                .setTranslation(35, 575)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("SMS");
var l4 = lables.createChild("text", "l4")
                .setTranslation(35, 775)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("FCR");

var l5 = lables.createChild("text", "l5")
                .setTranslation(35, 975)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("");

# Right button lables, from top to bottom (again)

var r1 = lables.createChild("text", "r1")
                .setTranslation(695, 175)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("DTC");
var r2 = lables.createChild("text", "r2")
                .setTranslation(695, 375)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("FLT");
var r3 = lables.createChild("text", "r3")
                .setTranslation(695, 575)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("WEP");
var r4 = lables.createChild("text", "r4")
                .setTranslation(695, 775)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("RWR");
var r5 = lables.createChild("text", "r5")
                .setTranslation(695, 975)      
                .setAlignment("left-center") 
                .setFont("B612/B612-Bold.ttf") 
                .setFontSize(22, 1.2)        
                .setColor(0,1,0)             
                .setText("");





var update = func() {
  # Main loop xd
  var cradx = getprop("fdm/jsbsim/fcs/cradx");
  var cradz = getprop("fdm/jsbsim/fcs/cradz");
  if (cradx == nil) {
       cradx = 0;
  }
  if (cradz == nil) {
       cradz = 0;
  }
  cursor.setTranslation(cradx,cradz); 
  var sch = getprop("controls/PRF/cursorx"); # Degrees of cursor
  var scz = getprop("controls/PRF/cursorz"); # Cursor range (0-1)
  var scr = misc.scalenum(scz, 0, 1, 0, -412);
  if (sch == nil) {
       sch = 0;
  }
  if (scr == nil) {
       scr = 0;
  }
  var scxscaled = -scr * math.sin(sch * D2R);
  var scyscaled = scr * math.cos(sch * D2R);
  sitcursor.setTranslation(scxscaled,scyscaled); 
  if ((getprop(mfdval)) != 0) {
       MAIN.setVisible(0);
  }
  if ((getprop(mfdval)) == 0) {
       MAIN.setVisible(1);
  }
if ((getprop(mfdval)) == 6) { # FUEL
       FCR.setVisible(0);
FCRMAIN.setVisible(0);
       ENG.setVisible(0);
ENGPT.setVisible(0);ENGPT.setVisible(0);
       RWR.setVisible(0);
SIT.setVisible(0);
       SMS.setVisible(0);
       WEAPONS.setVisible(0);
       FUEL.setVisible(1);
       FUELTEXT.setVisible(1);
       FLT.setVisible(0);
       flare.setText("");
       chaff.setText("");
       prgm.setText("");
       prgmname.setText("");
       cs1.setText("");
       cs2.setText("");
       cs3.setText("");
       cs4.setText("");
       cs5.setText("");
       cs6.setText("");
       cs7.setText("");
       cs8.setText("");
       wepname.setText("");
wepnameinfoa.setText("");
wepnameinfob.setText("");
wepnameinfoc.setText("");
       r1.setText("");
       r2.setText("");
       r3.setText("");
       r4.setText("");
       r5.setText("");
       l1.setText("");
       l2.setText("");
       l3.setText("");
       l4.setText("");
       l5.setText("");
       rng.setText("");
       #FUELREM
       #FUELBG
       FUELREM.setText("TOTAL: " ~ sprintf("%.1f", getprop("consumables/fuel/total-fuel-lbs") ~ "") ~ " lbs");
       FUELBG.setText("BINGO: " ~ sprintf("%.1f", getprop("f22/bingo") ~ "") ~ " lbs");
       # F1A
       F1A.setText("F-1A " ~ sprintf("%.0f", getprop("consumables/fuel/tank[0]/level-lbs") ~ "") ~ "lbs");
       # F1B
       F1B.setText("F-1B " ~ sprintf("%.0f", getprop("consumables/fuel/tank[1]/level-lbs") ~ "") ~ "lbs");
       # F2
       F2.setText("F-2 " ~ sprintf("%.0f", getprop("consumables/fuel/tank[2]/level-lbs") ~ "") ~ "lbs");
       # Following just have number:
       # A1R/L
       A1R.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[3]/level-lbs") ~ ""));
       A1L.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[4]/level-lbs") ~ ""));
       # Following just have lbs trailer
       # A3R/L
       A3R.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[7]/level-lbs") ~ "") ~ "lbs");
       A3L.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[8]/level-lbs") ~ "") ~ "lbs");
       # A2R/L
       A2R.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[5]/level-lbs") ~ "") ~ "lbs");
       A2L.setText("" ~ sprintf("%.0f", getprop("consumables/fuel/tank[6]/level-lbs") ~ "") ~ "lbs");
       
  } else {
       FUEL.setVisible(0);
       FUELTEXT.setVisible(0);
  }
  if (getprop(mfdval) == 3) { # WEP page
       # main page
       ENG.setVisible(0);
       ENGPT.setVisible(0);
       RWR.setVisible(0);
       SIT.setVisible(0);
       FCR.setVisible(0);
       FCRMAIN.setVisible(0);
       WEAPONS.setVisible(0);
       SMS.setVisible(0);
       FLT.setVisible(0);
       WEP.setVisible(1);
       r1.setText("FCR");
       r2.setText("SIT");
       r3.setText("TX");
       r4.setText("+ST");
       r5.setText("");
       l1.setText("");
       l2.setText("");
       l3.setText("");
       l4.setText("GPS");
       l5.setText("FCR");
       rng.setText("");
       gplat.setText(getprop("controls/wep/maincoord/lat"));
       gplon.setText(getprop("controls/wep/maincoord/lon"));
       gpalt.setText(getprop("controls/wep/maincoord/alt"));
       gpinfoa.setText(getprop("controls/wep/infoa"));
       gpinfob.setText(getprop("controls/wep/infob"));
       gpinfoc.setText(getprop("controls/wep/infoc"));
  } else {
       WEP.setVisible(0);
  }
  if (getprop(mfdval) == 2) { # FCR Scripting
    WEAPONS.setVisible(0);
    SMS.setVisible(0);
    RWR.setVisible(0);
SIT.setVisible(0);
    ENG.setVisible(0);
ENGPT.setVisible(0);
    FCR.setVisible(1);
FCRMAIN.setVisible(1); # engage the fcr 
    adi.setCenter(375,585);
    
    # ok heres the deal on rotation, math.pi is 360 deg, So pi and -pi will result in the same thing, a 360 turn clockwise and counter-clockwise.
    var rolldeg = getprop("orientation/roll-deg");
    var ptchdeg = getprop("orientation/pitch-deg");
    var rollscaled = misc.scalenum(rolldeg, -360, 360, -2*math.pi, 2*math.pi);
    var ptchscaled = misc.scalenum(ptchdeg, -90, 90, 375, -375);
    adi.setRotation(rollscaled);
    adi.setTranslation(0,ptchscaled);


    var radarmode = getprop("instrumentation/radar/mode/main");
    var radarzoom = getprop("instrumentation/radar/mode/zoom");
    var radarrang = getprop("instrumentation/radar/range");
    if (radarmode == 0) {
       r1.setText("TWS");
    }
    if (radarmode == 1) {
       r1.setText("RWS");
    }
    if (radarmode == 2) {
       r1.setText("ACM");
    }
    if (radarmode == 3) {
       # side looking rads
       r1.setText("SLR");
    }
    if (radarmode == 5) {
       # ag
       r1.setText("AG");
    }
    if (radarmode == 4) {
       # jammer
       r1.setText("JAM");
    }
    if (radarzoom == 1) {
       r2.setText("EXP");
    } else {
       r2.setText("NORM");
    }
    r3.setText("");
    r4.setText("");
    r5.setText("");
    l1.setText("↑");
    l2.setText("↓");
    l3.setText("");
    l4.setText("");
    l5.setText("");
    rng.setText(sprintf("%d", radarrang));
    if (getprop("su-27/instrumentation/N010-radar/emitting") == 0) {
      radstb.setText("RADAR STANDBY");
    } else {
       radstb.setText("");
       #print("The radar is active!");
       # Blip rendering
       var radscaled = misc.scalenum(getprop("instrumentation/radar2/sweep-marker-norm"),-1, 1, -325, 325);
       horizrad.setTranslation(radscaled,0);
       if (getprop("instrumentation/radar/lock2") != 0) {
              var ae1 = getprop("controls/radar/lockedcallsign");
              var ae2 = getprop("controls/radar/lockedrange");
              var ae3 = customrcs.getaircraftname(ae1);
              if (ae1 == nil) {
                     ae1 = "None";
              }
              if (ae2 == nil) {
                     ae2 = "0";
              }
              if (ae3 == nil) {
                     ae2 = "Unknown";
              }
              radstb.setText("RADAR LOCKED");
              radarcallsign.setText(ae1);
              lockedrange.setText("RNG: " ~ ae2 ~ "nm");
              lockedplane.setText(ae3);
       } else {
              radstb.setText("");
              radarcallsign.setText("");
              lockedrange.setText("");
              lockedplane.setText("");
       }
       var list = props.globals.getNode("/instrumentation/radar2/marker").getChildren("mark");
       var total = size(list);
       var mpid = 0;
       for(var i = 0; i < total; i += 1) {
              # Create a blip
              var mpstr = "/instrumentation/radar2/marker/mark[" ~ i ~ "]";
              if (getprop(""~mpstr~"/display") == 1) {
                     bliparray[i].setVisible(1);
                     var locx = getprop("instrumentation/radar2/marker/mark["~i~"]/location-x"); # this is -10 to 10 btw
                     var locz = getprop("instrumentation/radar2/marker/mark["~i~"]/range"); # the range is 0 - 10
                     # New code:
                     var radcs = getprop("instrumentation/radar2/marker/mark["~i~"]/callsign");
                     if (getprop("/instrumentation/radar/lock2") != 0 and f22.checklockedcallsigns(radcs)) {
                            var mpid = getprop("instrumentation/radar2/marker/mark["~i~"]/mpid");
                            var fori = getprop("/ai/models/multiplayer[" ~ i ~ "]/orientation/true-heading-deg");
                            # This boi is being locked. 
                            # lets show a more detailed blip on him xd
                            spbliparray[i].setVisible(1);
                            scaledX = misc.scalenum(locx, -10, 10, -315, 315) * 1.3333333; #  yae
                            scaledZ = misc.scalenum(-locz, 0, -10, -355, 355) * 1.3333333; #   ae
                            scaledZ = (355 - scaledZ) - (355 / 2) - (355 / 4) - (355 / 8); #   ae, ae, ae??   yae! thingy thingy thingy ae thingy ae thingy nae.   nae.    ...  nae. turns out you have to subtract half of the screen instead of adding it
                            spbliparray[i].setCenter(512,512);
                            spbliparray[i].setTranslation(scaledX,scaledZ); # ae
                            spbliparray[i].setRotation((fori - getprop("/orientation/heading-deg") + 180)*D2R); # i think?
                            
                     } else {
                            spbliparray[i].setVisible(0);
                     }
                     if (locx == nil) {
                            locx = 0;
                     }
                     if (locz == nil) {
                            locz = 0;
                     }
                     
                     # locx has -10 for full left, +10 for full right, 0 for the center xd
                     # locz has 0 to 10 for range, lets say the radar range was 40, 0 would be 0nm, 5 would be 20nm, 10 would be 40nm away
                     # The blip exists and it probably needs to be updated (maybe)
                     # X=315 Y=355 This is the bottom right corner
                     # X=-315 Y=-355 This is the top right corner
                     
                     # scaling

                     # very complex, cant use jsbsim to scale no more, so ae
                     scaledX = misc.scalenum(locx, -10, 10, -315, 315); #  yae
                     scaledZ = misc.scalenum(-locz, 0, -10, -355, 355); #ae
                     scaledZ = (355 - scaledZ) - (355 / 2) - (355 / 4) - (355 / 8); # ae, ae, ae??   yae! thingy thingy thingy ae thingy ae thingy nae.   nae.    ...  nae. turns out you have to subtract half of the screen instead of adding it
                    #print("scaledz"); # ae
                    #print(scaledZ);
                    #print("scaledX");
                    #print(scaledX);
                    #print("we scaled xd"); # ae
                     # nae
                     bliparray[i].setTranslation(scaledX,scaledZ); # ae
              } else {
                     # disappeared
                     spbliparray[i].setVisible(0);
                     bliparray[i].setVisible(0);
                     bliparray[i].setTranslation(0,0);
              }
       }
    }
  } elsif (getprop(mfdval) == 0) {
       # main page
       ENG.setVisible(0);
ENGPT.setVisible(0);
       RWR.setVisible(0);
SIT.setVisible(0);
       FCR.setVisible(0);
FCRMAIN.setVisible(0);
       WEAPONS.setVisible(0);
       SMS.setVisible(0);
       FLT.setVisible(0);
       r1.setText("DTC");
       r2.setText("FLT");
       r3.setText("WEP");
       r4.setText("RWR");
       r5.setText("");
       l1.setText("ENG");
       l2.setText("FUEL");
       l3.setText("SMS");
       l4.setText("FCR");
       l5.setText("");
       rng.setText("");
  } elsif (getprop(mfdval) == 8) {
       # SIT
       # "Gods eye view"
       ENG.setVisible(0);
       ENGPT.setVisible(0);
       RWR.setVisible(0);
       SIT.setVisible(1);
       FCR.setVisible(0);
FCRMAIN.setVisible(0);
       WEAPONS.setVisible(0);
       SMS.setVisible(0);
       FLT.setVisible(0);
       r1.setText("DCLT");
       r2.setText("");
       r3.setText("");
       r4.setText("SAM");
       r5.setText("");
       l1.setText("↑");
       l2.setText("↓");
       l3.setText("STPT");
       l4.setText("TGT");
       l5.setText("");
       var radarrang = getprop("controls/PRF/range");
       rng.setText(sprintf("%d", radarrang));
       # Render friendlies in battle field
       # DLCode
       var list = props.globals.getNode("/controls/PRF/").getChildren("friend");
       var total = size(list);
       var mpid = 0;
       for(var i = 0; i < total; i += 1) {
              # Create a blip
              var mpstr = "/controls/PRF/friend[" ~ i ~ "]";
              if (getprop(""~mpstr~"/istracked") != nil and getprop(""~mpstr~"/istracked") == 1) {
                     dlarray[i].setVisible(1);
                     var fhdg = getprop(""~mpstr~"/lrnorm"); # this is target heading - ourheading
                     var frng = getprop(""~mpstr~"/scaledrange"); # the range is 0 - 1
                     if (fhdg == nil) {
                            fhdg = 0;
                     }
                     if (frng == nil) {
                            frng = 0;
                     }
                     scaledrange = misc.scalenum(frng, 0, 1, 0, -412);
                     # First rotation
                     dlarray[i].setCenter(512,512);
                     var fori = getprop(""~mpstr~"/orientation");
                     dlarray[i].setRotation((fori - getprop("/orientation/heading-deg") + 180)*D2R); # i think?
                     var xscaled = -scaledrange * math.sin(fhdg * D2R);
                     var yscaled = scaledrange * math.cos(fhdg * D2R);
                     dlarray[i].setTranslation(xscaled,yscaled); # ae
              } else {
                     # disappeared
                     dlarray[i].setVisible(0);
                     dlarray[i].setTranslation(0,0); # Return to center
              }
       }
       #
       # Bandit code
       #
       var list = props.globals.getNode("/controls/PRF/").getChildren("contact");
       var total = size(list);
       var mpid = 0;
       for(var i = 0; i < total; i += 1) {
              # Create a blip
              var mpstr = "/controls/PRF/contact[" ~ i ~ "]";
              if (getprop(""~mpstr~"/istracked") != nil and getprop(""~mpstr~"/istracked") == 1) {
                     bdarray[i].setVisible(1);
                     var fhdg = getprop(""~mpstr~"/lrnorm"); # this is target heading - ourheading
                     var frng = getprop(""~mpstr~"/scaledrange"); # the range is 0 - 1
                     if (fhdg == nil) {
                            fhdg = 0;
                     }
                     if (frng == nil) {
                            frng = 0;
                     }
                     scaledrange = misc.scalenum(frng, 0, 1, 0, -412);
                     # First rotation
                     bdarray[i].setCenter(512,512);
                     var fori = getprop(""~mpstr~"/orientation");
                     bdarray[i].setRotation((fori - getprop("/orientation/heading-deg") + 180)*D2R); # i think?
                     var xscaled = -scaledrange * math.sin(fhdg * D2R);
                     var yscaled = scaledrange * math.cos(fhdg * D2R);
                     bdarray[i].setTranslation(xscaled,yscaled); # ae
              } else {
                     # disappeared
                     bdarray[i].setVisible(0);
                     bdarray[i].setTranslation(0,0); # Return to center
              }
       }
       
       
       #dlarray[ae].moveTo(512, 512) #
       #.lineTo(512, 542) # draw vertical line
       #.set("stroke", "rgba(0,255,0,1)") 
       #.set("stroke-width", 3)
       #.moveTo(512 - 10, 512)
       #.arcSmallCWTo(10, 10, 0, 512 + 10, 512)
       #.arcSmallCWTo(10, 10, 0, 512 - 10, 512)
       #.close();

              
       # Steerpoints-n-Sam_cirlces
       var radarrang = getprop("controls/PRF/range");
       if (getprop("controls/PRF/oldrange") != radarrang) {
              # The range has changed. we must rescale it
              setprop("controls/PRF/oldrange", radarrang);
              # Delete all of circles
              for(var i = 0; i < size(samarray); i += 1) {
                     if (samarray[i] != nil) {
                            samarray[i].del();
                     }
              }
              samarray = []; # Remove all threat circles, force a regen.
              for(var i = 0; i < size(samarrayname); i += 1) {
                     if (samarrayname[i] != nil) {
                            samarrayname[i].del();
                     }
              }
              samarrayname = []; # Remove all threat circles, force a regen.
              # STPT's
              for(var i = 0; i < size(stptarrayname); i += 1) {
                     if (stptarrayname[i] != nil) {
                            stptarrayname[i].del();
                     }
              }
              stptarrayname = []; # Remove all threat circles, force a regen.
              for(var i = 0; i < size(stptarray); i += 1) {
                     if (stptarray[i] != nil) {
                            stptarray[i].del();
                     }
              }
              stptarray = []; # Remove all threat circles, force a regen.
       }
       var list = props.globals.getNode("/controls/PRF/circles/").getChildren("circle");
       var total = size(list);
       var mpid = 0;
       # MFD Wont do any coord computing because its more optimized to do it with just RAD.nas (otherwise all 3 MFD's are doing it)
       # Plus it only gets computed when the SIT page is active. it wont be portable outside of MFD system.
       var circles = getprop("/controls/PRF/circles/ammount");
       if (circles != 0) {
              for(var i = 1; i < (circles + 1); i += 1) {
                     # Varibles of the circle
                     var vectorindex = i-1;
                     var circlename = getprop("/controls/PRF/circles/circle["~i~"]/name");
                     var radius = getprop("/controls/PRF/circles/circle["~i~"]/radius-nm");
                     var color = getprop("/controls/PRF/circles/circle["~i~"]/color");
                     var distance = getprop("/controls/PRF/circles/circle["~i~"]/compute/range-ep"); # epicenter-nautical-miles
                     var fhdg = getprop("/controls/PRF/circles/circle["~i~"]/compute/lrnorm");
                     # Worlds biggest nil detector
                     if (circlename != nil and radius != nil and color != nil and distance != nil and fhdg != nil) {
                            var radscaled = misc.scalenum(radius, 0, radarrang, 0, -412);
                            var epscaled =  misc.scalenum(distance, 0, radarrang, 0, -412);
                            if (size(samarray) != circles) {
                                   # There are more circles in prop than on screen
                                   # Create a new circle
                                   # Background color 0.00784, 0.00784, 0.0823
                                   #var newcircle = SIT.createChild("path");
                                   var newcircle = SIT.createChild("path")
                                          .set("stroke", "rgba("~color~",1)")
                                          .moveTo(512 - radscaled, 512)
                                          .arcSmallCWTo(radscaled, radscaled, 0, 512 + radscaled, 512)
                                          .arcSmallCWTo(radscaled, radscaled, 0, 512 - radscaled, 512);
                                   # Stroke to setColor(r,g,b); converter
                                   var colortext = split(",",color);
                                   var red = num(colortext[0]) / 255;
                                   var green = num(colortext[1]) / 255;
                                   var blue = num(colortext[2]) / 255;
                                   var newname = SIT.createChild("text", "newname")
                                          .setTranslation(512, 512)    
                                          .setAlignment("center-center") 
                                          .setFont("B612/B612-Bold.ttf") 
                                          .setFontSize(18, 1.2)        
                                          .setColor(red,green,blue)             
                                          .setText(""~circlename); # For testing
                                   append(samarray, newcircle);
                                   append(samarrayname, newname);
                            }
                            var thecircle = samarray[vectorindex]; # Apply .setTranslation(x,y); to this boi lol xddd aeaeae
                            var thename = samarrayname[vectorindex];
                            var xscaled = -epscaled * math.sin(fhdg * D2R);
                            var yscaled =  epscaled * math.cos(fhdg * D2R);
                            thecircle.setTranslation(xscaled,yscaled);
                            thename.setTranslation(xscaled+512,yscaled+512);
                            thename.setText(""~circlename);
                     } else {
                            # print("WARN: Some variables are nil!");
                            break;
                     }

              }
       }
       # STPT's
       #compute/range
       #compute/lrnorm
       #compute/heading-true
       var STPTS = getprop("/controls/PRF/stpt/ammount");
       if (STPTS != 0) {
              for(var i = 1; i < (STPTS + 1); i += 1) {
                     var vectorindex = i-1; # Nasal array index
                     var stptname = getprop("/controls/PRF/stpt/stpt["~i~"]/name");
                     var color = getprop("/controls/PRF/stpt/stpt["~i~"]/color");
                     var distance = getprop("/controls/PRF/stpt/stpt["~i~"]/compute/range"); # epicenter-nautical-miles
                     var fhdg = getprop("/controls/PRF/stpt/stpt["~i~"]/compute/lrnorm");
                     var rhdg = getprop("/controls/PRF/stpt/stpt["~i~"]/compute/heading-true");
                     # Worlds biggest nil detector
                     if (stptname != nil and color != nil and distance != nil and fhdg != nil and rhdg != nil) {
                            if (size(stptarray) != STPTS) {
                                   # Create a new STPT Array
                                   var newcircle = SIT.createChild("path")
                                          .set("stroke", "rgba(" ~ color ~ ",1)") 
                                          .set("stroke-width", 3)
                                          .moveTo(512 - 5, 512)
                                          .arcSmallCWTo(5, 5, 0, 512 + 5, 512)
                                          .arcSmallCWTo(5, 5, 0, 512 - 5, 512);
                                   # Stroke to setColor(r,g,b); converter
                                   var colortext = split(",",color);
                                   var red = num(colortext[0]) / 255;
                                   var green = num(colortext[1]) / 255;
                                   var blue = num(colortext[2]) / 255;
                                   var newname = SIT.createChild("text", "newname")
                                          .setTranslation(512, 492) # Down 20 units   
                                          .setAlignment("center-center") 
                                          .setFont("B612/B612-Bold.ttf") 
                                          .setFontSize(18, 1.2)        
                                          .setColor(red,green,blue)             
                                          .setText(""~stptname); # For testing
                                   append(stptarray, newcircle);
                                   append(stptarrayname, newname);
                            }
                            var thecircle = stptarray[vectorindex]; # Apply .setTranslation(x,y); to this boi lol xddd aeaeae
                            var thename = stptarrayname[vectorindex];
                            var ds =  misc.scalenum(distance, 0, radarrang, 0, -412);
                            var xscaled = -ds * math.sin(fhdg * D2R);
                            var yscaled =  ds * math.cos(fhdg * D2R);
                            thecircle.setTranslation(xscaled,yscaled);
                            thename.setTranslation(xscaled+512,yscaled+502);
                            thename.setText(""~stptname);
                     }
              }
       }



  } elsif (getprop(mfdval) == 1) {
       # SMS
       FCR.setVisible(0);
FCRMAIN.setVisible(0);
       ENG.setVisible(0);
       ENGPT.setVisible(0);
       RWR.setVisible(0);
       SIT.setVisible(0);
       SMS.setVisible(1);
       FLT.setVisible(0);
       WEAPONS.setVisible(1);
       flare.setText("");
       chaff.setText("");
       prgm.setText("");
       prgmname.setText("");
       cs1.setText("");
       cs2.setText("");
       cs3.setText("");
       cs4.setText("");
       cs5.setText("");
       cs6.setText("");
       cs7.setText("");
       cs8.setText("");
       if (getprop("controls/armament/selected-weapon") == "Aim-9x") {
              jatm.setVisible(0);
              sidewinder.setVisible(1);
              amraam.setVisible(0);
              sdb.setVisible(0);
              jdam.setVisible(0);
       }
       if (getprop("controls/armament/selected-weapon") == "Aim-120") {
              jatm.setVisible(0);
              sidewinder.setVisible(0);
              amraam.setVisible(1);
              sdb.setVisible(0);
              jdam.setVisible(0);
       }
       if (getprop("controls/armament/selected-weapon") == "Aim-260") {
              jatm.setVisible(1);
              sidewinder.setVisible(0);
              amraam.setVisible(0);
              sdb.setVisible(0);
              jdam.setVisible(0);
       }
       if (getprop("controls/armament/selected-weapon") == "GBU-39") {
              jatm.setVisible(0);
              sidewinder.setVisible(0);
              amraam.setVisible(0);
              sdb.setVisible(1);
              jdam.setVisible(0);
       }
       if (getprop("controls/armament/selected-weapon") == "JDAM") {
              jatm.setVisible(0);
              sidewinder.setVisible(0);
              amraam.setVisible(0);
              sdb.setVisible(0);
              jdam.setVisible(1);
       }
       wepname.setText(getprop("controls/armament/selected-weapon"));
       # Update wep info
       wepnameinfoa.setText("Maximum Range: " ~ sprintf("%d", getprop("controls/armament/missile/max-detectionrngnm")) ~ " NM");
       wepnameinfob.setText("Status: Ready");
       wepnameinfoc.setText("FCS Version 2308.38.8B");
       r1.setText("");
       r2.setText("");
       r3.setText("");
       r4.setText("AUTO");
       r5.setText("ADEP");
       l1.setText("A/A");
       l2.setText("A/G");
       l3.setText("CMS");
       l4.setText("XAM");
       l5.setText("ECM");
       rng.setText("");
  } elsif (getprop(mfdval) == 9) {
       # SMS --> CMS
       FCR.setVisible(0);
FCRMAIN.setVisible(0);
       SMS.setVisible(1);
       wepname.setText("");
wepnameinfoa.setText("");
wepnameinfob.setText("");
wepnameinfoc.setText("");
       flare.setText("Flare: " ~ sprintf("%d", getprop("f22/flare")) ~ "");
       chaff.setText("Chaff: " ~ sprintf("%d", getprop("f22/chaff")) ~ "");
       prgm.setText("Program: " ~ sprintf("%d", getprop("controls/CMS/prgmselected")) ~ "");
       prgmname.setText("Program Name: " ~ getprop("controls/CMS/prgmname") ~ "");
       r1.setText("");
       r2.setText("");
       r3.setText("");
       r4.setText("");
       r5.setText("");
       l1.setText("1");
       l2.setText("2");
       l3.setText("3");
       l4.setText("4");
       l5.setText("5");
       rng.setText("");
  } elsif (getprop(mfdval) == 80) { 
       # SMS --> Multishot
       r1.setText("");
       r2.setText("");
       r3.setText("");
       r4.setText("");
       r5.setText("");
       l1.setText("RADAR");
       l2.setText("NEXT");
       l3.setText("PREV");
       l4.setText("RSET");
       l5.setText("TOGL");
       rng.setText("");
       flare.setText("");
       chaff.setText("");
       prgm.setText("" ~ getprop("controls/armament/multishot/message"));
       prgmname.setText("Editing Target / Trigger will fire " ~ sprintf("%d", getprop("controls/armament/multishot/numcallsign")) ~ " weapons");

       cs1.setText(getprop("controls/armament/multishot/callsign1"));
       cs2.setText(getprop("controls/armament/multishot/callsign3"));
       cs3.setText(getprop("controls/armament/multishot/callsign5"));
       cs4.setText(getprop("controls/armament/multishot/callsign7"));

       cs5.setText(getprop("controls/armament/multishot/callsign2"));
       cs6.setText(getprop("controls/armament/multishot/callsign4"));
       cs7.setText(getprop("controls/armament/multishot/callsign6"));
       cs8.setText(getprop("controls/armament/multishot/callsign8"));
       wepname.setText("");
wepnameinfoa.setText("");
wepnameinfob.setText("");
wepnameinfoc.setText("");
       


  } elsif (getprop(mfdval) == 5) { 
    FCR.setVisible(0);
FCRMAIN.setVisible(0);
    SMS.setVisible(0);
    WEAPONS.setVisible(0);
    ENG.setVisible(0);
ENGPT.setVisible(0);
    FLT.setVisible(0);
    RWR.setVisible(1);
    r1.setText("");
    r2.setText("");
    r3.setText("");
    r4.setText("");
    r5.setText("");
    l1.setText("");
    l2.setText("");
    l3.setText("");
    l4.setText("");
    l5.setText("");   
  } elsif (getprop(mfdval) == 4) { 
    FCR.setVisible(0);
FCRMAIN.setVisible(0);
    WEAPONS.setVisible(0);
    SMS.setVisible(0);
    ENG.setVisible(0);
ENGPT.setVisible(0);
    FLT.setVisible(1);
    RWR.setVisible(0);
SIT.setVisible(0);
    r1.setText("");
    r2.setText("");
    r3.setText("");
    r4.setText("");
    r5.setText("");
    l1.setText("");
    l2.setText("");
    l3.setText("");
    l4.setText("");
    l5.setText("");
    aoa.setText("AOA: " ~ sprintf("%d", getprop("/orientation/alpha-deg")) ~ "");
    gload.setText("G: " ~ sprintf("%d", getprop("/accelerations/pilot-gdamped")) ~ "");
    fcs.setText("FCS: " ~ sprintf("%s", getprop("f22/fcs/mode")) ~ "");
    flp.setText("FLAPS: " ~ sprintf("%d",getprop("fdm/jsbsim/fcs/flap-pos-deg")) ~ "");
  } elsif (getprop(mfdval) == 7) { # ENG 
    FCR.setVisible(0);
FCRMAIN.setVisible(0);
    SMS.setVisible(0);
    WEAPONS.setVisible(0);
    RWR.setVisible(0);
SIT.setVisible(0);
    FLT.setVisible(0);
    ENG.setVisible(1);
    ENGPT.setVisible(1);
    # 0% is 0, 100% is 270
    var e0 = misc.scalenum(getprop("/fdm/jsbsim/fcs/effected0n1"), 0, 100, 0, 270);
    var e1 = misc.scalenum(getprop("/fdm/jsbsim/fcs/effected1n1"), 0, 100, 0, 270);
    var eg0 = misc.scalenum(getprop("/fdm/jsbsim/fcs/engine0-egt"), 0, 100, 0, 270);
    var eg1 = misc.scalenum(getprop("/fdm/jsbsim/fcs/engine1-egt"), 0, 100, 0, 270);
    pt1.setRotation(e0*D2R);
    pt2.setRotation(e1*D2R);
    pt3.setRotation(eg0*D2R);
    pt4.setRotation(eg1*D2R);
    r1.setText("");
    r2.setText("");
    r3.setText("");
    r4.setText("");
    r5.setText("");
    l1.setText("");
    l2.setText("");
    l3.setText("");
    l4.setText("");
    l5.setText("");
    rpm1.setText(sprintf("%d", getprop("/fdm/jsbsim/fcs/effected0n1")));
    rpm2.setText(sprintf("%d", getprop("/fdm/jsbsim/fcs/effected1n1")));
    egt1.setText(sprintf("%d", getprop("/engines/engine[0]/egt-degf")));
    egt2.setText(sprintf("%d", getprop("/engines/engine[1]/egt-degf")));
  } else {
    #print("No FCR Screen");
    FCR.setVisible(0);
FCRMAIN.setVisible(0);
  }
  #print("End of update loop");
  settimer(func update(), 0);
}

# Copied from the HUD
var init = setlistener("/sim/signals/fdm-initialized", func() {
  removelistener(init); # only call once
  if (getprop("sim/signals/fdm-initialized") == 1) {
     var therwr = rwrs.RWRCanvas.new("RWRCanvas", RWR, [375,585/2],768);
     timer = maketimer(0.5, func therwr.update());
     timer.start();
   }
  update();
});