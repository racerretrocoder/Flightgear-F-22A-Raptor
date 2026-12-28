# Data Cartridge for the F-22A Raptor
# All code written by Phoenix
# This can be used to share CMDS prgms, set datalink, COMM Radios, Other settings
# Including Sam Cirlces, STPTs, and other SIT Information
setprop("f22/dtcdesc","");
var canexec = 0;


var readslot = func(datacart,pointer) {
    # Read GPS Coordnites
        print("DTC.nas: SLOTCOORD");
        var line1 = split(":",datacart[pointer + 1]);
        print("lat");
        print(line1[0]);
        var lat = num(line1[0]);   
        var line2 = split(":",datacart[pointer + 2]);
        print("lon");
        print(line2[0]);
        var lon = num(line2[0]);   
        var line3 = split(":",datacart[pointer + 3]);
        print("alt");
        print(line3[0]);
        var alt = num(line3[0]);   
        var line4 = split(":",datacart[pointer + 4]);
        print("slot");
        print(line4[0]);
        var slot = num(line4[0]);   
        setprop("controls/radar/slot[" ~ slot ~ "]/lat",lat);
        setprop("controls/radar/slot[" ~ slot ~ "]/lon",lon);
        setprop("controls/radar/slot[" ~ slot ~ "]/alt",alt);
        print("DTC.nas: Slot " ~ slot ~ " coordnites added");
    }

    # Datalink
    var readdatalink = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        print("Datalink config mode enabled -->");
        print(line1[0]);
        if (line1[0] == "CODE") {
            var line2 = split(":", datacart[pointer + 2]);    
            var code = num(line2[0]);   
            print("DTC.nas: Datalink code changed to: "~code);
            setprop("instrumentation/datalink/channel",code);
        }
    }

    # BINGO
    var readbingo = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        print("DTC BINGO:");
        print(line1[0]);
        var code = num(line1[0]);   
        print("DTC.nas: Bingo Fuel changed to: "~code);
        setprop("f22/bingo",code);
    }
    # MFD
    var readmfd = func(datacart,pointer) {
        print("DTC.nas: READMFD");
        # MFD: 
        # L: 
        # C: 
        # R: 
        # LL: 

        var line1 = split(":",datacart[pointer + 1]);
        print("LMFD");
        print(line1[0]);
        var lmfd = num(line1[0]);   
        var line2 = split(":",datacart[pointer + 2]);
        print("CMFD");
        print(line2[0]);
        var cmfd = num(line2[0]);   
        var line3 = split(":",datacart[pointer + 3]);
        print("RMFD");
        print(line3[0]);
        var rmfd = num(line3[0]);   
        var line4 = split(":",datacart[pointer + 4]);
        print("LLMFD");
        print(line4[0]);
        var llmfd = num(line4[0]);   
        setprop("systems/MFD/modemfdc",cmfd);
        setprop("systems/MFD/modemfdl",lmfd);
        setprop("systems/MFD/modemfdr",rmfd);
        setprop("systems/MFD/modemfdll",llmfd);
        print("DTC.nas: MFD's setup from DTC");
    }
    var readsecurevoice = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        print(line1[0]);
        if(line1[0] == "P"){var mode = 0;}
        if(line1[0] == "C"){var mode = 1;}
        if(line1[0] == "LD"){var mode = 2;}
        if(line1[0] == "RV"){var mode = 3;}
        var line2 = split(":",datacart[pointer + 2]);
        print(line2[0]);
        if(line2[0] == "1"){var type = 0;}
        if(line2[0] == "2"){var type = 1;}
        if(line2[0] == "3"){var type = 2;}
        if(line2[0] == "4"){var type = 3;}
        if(line2[0] == "5"){var type = 4;}
        if(line2[0] == "6"){var type = 5;}
        if(line2[0] == "Z"){var type = 6;}
        if(line2[0] == "ALL"){var type = 7;}
        var line3 = split(":",datacart[pointer + 3]);
        print(line3[0]);
        if(line3[0] == "OFF"){var main = 0;}
        if(line3[0] == "ON"){var main = 1;}
        if(line3[0] == "TD"){var main = 2;}
        var line4 = split(":",datacart[pointer + 4]);
        print(line4[0]);

        if(line4[0] == ""){var cipher = 0;} else {
            var cipher = num(line4[0]);
            if (cipher == nil) {
                cipher == 0;
            }
        }
        print("DTC.nas: KY-58 Update");
        setprop("controls/ky58/mode",mode);
        setprop("controls/ky58/type",type);
        setprop("controls/ky58/main",main);
        setprop("controls/ky58/cipherkey",cipher);
    }

    var readscrlog = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        print("SCREENLOG:");
        print(line1[0]);
        var msg = line1[0];   
        screen.log.write(msg);
        print("from DTC Cart: SCREENLOG: "~msg);
    }
    var readdtcdesc = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        print("DTCDESC:");
        print(line1[0]);
        var msg = line1[0];   
        setprop("f22/dtcdesc",msg);
        print("from DTC Cart: DTCDESC: "~msg);
    }

    # Chaff Flare Programs
    var readcmdsdata = func(datacart,pointer) {
    print("Found CMDS!");
    screen.log.write("Found CMDS's Programs on the DTC");
    # ok we know that the datacart[pointer] == "CMDS:" lets see whats below
    # Expect "PRGM1" or "PRGM2", etc
    var entries = size(datacart) - pointer;
    for(var i = 0; i < entries; i += 1) { # start at 0
            print("i = "~i~ "\n");
        var line1 = split(":", datacart[pointer + i]);
        if (line1[0] == "PRGM1") {
            print("Found PRGM1");
            # Program1!

            var listname = split(":",datacart[pointer + i + 1]);
            var prgmname = listname[0];
            setprop("controls/CMS/prgm1name",prgmname);
            var letter = "a";
            # data1 = getprop("controls/CMS/" ~ letter ~ "1");     #   can Chaff on press of the button
            # data2 = getprop("controls/CMS/" ~ letter ~ "2");     #   can Flare on press of the button
            # data3 = getprop("controls/CMS/" ~ letter ~ "3");     #   Chaff delay per release
            # data4 = getprop("controls/CMS/" ~ letter ~ "4");     #   Flare delay per release
            # data5 = getprop("controls/CMS/" ~ letter ~ "5");     #   amnt Chaff to release in 1 sequence
            # data6 = getprop("controls/CMS/" ~ letter ~ "6");     #   amnt Flare to release in 1 sequence
            # data7 = getprop("controls/CMS/" ~ letter ~ "7");     #   Chaff Seq's
            # data8 = getprop("controls/CMS/" ~ letter ~ "8");     #   Flare Seq's
            # data9 = getprop("controls/CMS/" ~ letter ~ "9");     #   Chaff Delay per sequence
            # data10 = getprop("controls/CMS/" ~ letter ~ "10");   #   Flare Delay per sequence
            var data1 = split(":",datacart[pointer + i + 2]);
            var data2 = split(":",datacart[pointer + i + 3]);
            var data3 = split(":",datacart[pointer + i + 4]);
            var data4 = split(":",datacart[pointer + i + 5]);
            var data5 = split(":",datacart[pointer + i + 6]);
            var data6 = split(":",datacart[pointer + i + 7]);
            var data7 = split(":",datacart[pointer + i + 8]);
            var data8 = split(":",datacart[pointer + i + 9]);
            var data9 = split(":",datacart[pointer + i + 10]);
            var data10 = split(":",datacart[pointer + i + 11]);
            var num1 = num(data1[0]);setprop("controls/CMS/a1",num1);
            var num2 = num(data2[0]);setprop("controls/CMS/a2",num2);
            var num3 = num(data3[0]);setprop("controls/CMS/a3",num3);
            var num4 = num(data4[0]);setprop("controls/CMS/a4",num4);
            var num5 = num(data5[0]);setprop("controls/CMS/a5",num5);
            var num6 = num(data6[0]);setprop("controls/CMS/a6",num6);
            var num7 = num(data7[0]);setprop("controls/CMS/a7",num7);
            var num8 = num(data8[0]);setprop("controls/CMS/a8",num8);
            var num9 = num(data9[0]);setprop("controls/CMS/a9",num9);
            var num10 = num(data10[0]);setprop("controls/CMS/a10",num10);
            print("Data read from DTC on PRGM1!");
            print("CMDS PRGM1 Name: "~prgmname);
            print(num1);
            print(num2);
            print(num3);
            print(num4);
            print(num5);
            print(num6);
            print(num7);
            print(num8);
            print(num9);
            print(num10);
        }
        elsif (line1[0] == "PRGM2") {
            print("Found PRGM2");
            # Program2!
            var listname = split(":",datacart[pointer + 1]);
            var prgmname = listname[0];
            setprop("controls/CMS/prgm2name",prgmname);
            var letter = "b";
            var data1 = split(":",datacart[pointer + i + 2]);
            var data2 = split(":",datacart[pointer + i + 3]);
            var data3 = split(":",datacart[pointer + i + 4]);
            var data4 = split(":",datacart[pointer + i + 5]);
            var data5 = split(":",datacart[pointer + i + 6]);
            var data6 = split(":",datacart[pointer + i + 7]);
            var data7 = split(":",datacart[pointer + i + 8]);
            var data8 = split(":",datacart[pointer + i + 9]);
            var data9 = split(":",datacart[pointer + i + 10]);
            var data10 = split(":",datacart[pointer + i + 11]);
            var num1 = num(data1[0]);setprop("controls/CMS/b1",num1);
            var num2 = num(data2[0]);setprop("controls/CMS/b2",num2);
            var num3 = num(data3[0]);setprop("controls/CMS/b3",num3);
            var num4 = num(data4[0]);setprop("controls/CMS/b4",num4);
            var num5 = num(data5[0]);setprop("controls/CMS/b5",num5);
            var num6 = num(data6[0]);setprop("controls/CMS/b6",num6);
            var num7 = num(data7[0]);setprop("controls/CMS/b7",num7);
            var num8 = num(data8[0]);setprop("controls/CMS/b8",num8);
            var num9 = num(data9[0]);setprop("controls/CMS/b9",num9);
            var num10 = num(data10[0]);setprop("controls/CMS/b10",num10);
            print("Data read from DTC on PRGM2!");
            print("CMDS PRGM2 Name: "~prgmname);
            print(num1);
            print(num2);
            print(num3);
            print(num4);
            print(num5);
            print(num6);
            print(num7);
            print(num8);
            print(num9);
            print(num10);
            }   elsif (line1[0] == "PRGM3") {
            print("Found PRGM3");
            # Program3!
            var listname = split(":",datacart[pointer + i + 1]);
            var prgmname = listname[0];
            var letter = "c";
            setprop("controls/CMS/prgm3name",prgmname);
            var data1 = split(":",datacart[pointer + i + 2]);
            var data2 = split(":",datacart[pointer + i + 3]);
            var data3 = split(":",datacart[pointer + i + 4]);
            var data4 = split(":",datacart[pointer + i + 5]);
            var data5 = split(":",datacart[pointer + i + 6]);
            var data6 = split(":",datacart[pointer + i + 7]);
            var data7 = split(":",datacart[pointer + i + 8]);
            var data8 = split(":",datacart[pointer + i + 9]);
            var data9 = split(":",datacart[pointer + i + 10]);
            var data10 = split(":",datacart[pointer + i + 11]);
            var num1 = num(data1[0]);setprop("controls/CMS/c1",num1);
            var num2 = num(data2[0]);setprop("controls/CMS/c2",num2);
            var num3 = num(data3[0]);setprop("controls/CMS/c3",num3);
            var num4 = num(data4[0]);setprop("controls/CMS/c4",num4);
            var num5 = num(data5[0]);setprop("controls/CMS/c5",num5);
            var num6 = num(data6[0]);setprop("controls/CMS/c6",num6);
            var num7 = num(data7[0]);setprop("controls/CMS/c7",num7);
            var num8 = num(data8[0]);setprop("controls/CMS/c8",num8);
            var num9 = num(data9[0]);setprop("controls/CMS/c9",num9);
            var num10 = num(data10[0]); setprop("controls/CMS/c10",num10);
            print("Data read from DTC on PRGM3!");
            print("CMDS PRGM3 Name: "~prgmname);
            print(num1);
            print(num2);
            print(num3);
            print(num4);
            print(num5);
            print(num6);
            print(num7);
            print(num8);
            print(num9);
            print(num10);
            } elsif (line1[0] == "PRGM4") {
            print("Found PRGM4");
            # Program4!
            var listname = split(":",datacart[pointer + i + 1]);
            var prgmname = listname[0];
            setprop("controls/CMS/prgm4name",prgmname);
            var letter = "d";
            var data1 = split(":",datacart[pointer + i + 2]);
            var data2 = split(":",datacart[pointer + i + 3]);
            var data3 = split(":",datacart[pointer + i + 4]);
            var data4 = split(":",datacart[pointer + i + 5]);
            var data5 = split(":",datacart[pointer + i + 6]);
            var data6 = split(":",datacart[pointer + i + 7]);
            var data7 = split(":",datacart[pointer + i + 8]);
            var data8 = split(":",datacart[pointer + i + 9]);
            var data9 = split(":",datacart[pointer + i + 10]);
            var data10 = split(":",datacart[pointer + i + 11]);
            var num1 = num(data1[0]); setprop("controls/CMS/d1",num1);
            var num2 = num(data2[0]); setprop("controls/CMS/d2",num2);
            var num3 = num(data3[0]); setprop("controls/CMS/d3",num3);
            var num4 = num(data4[0]); setprop("controls/CMS/d4",num4);
            var num5 = num(data5[0]); setprop("controls/CMS/d5",num5);
            var num6 = num(data6[0]); setprop("controls/CMS/d6",num6);
            var num7 = num(data7[0]); setprop("controls/CMS/d7",num7);
            var num8 = num(data8[0]); setprop("controls/CMS/d8",num8);
            var num9 = num(data9[0]); setprop("controls/CMS/d9",num9);
            var num10 = num(data10[0]); setprop("controls/CMS/d10",num10);
            print("Data read from DTC on PRGM4!");
            print("CMDS PRGM4 Name: "~prgmname);
            print(num1);
            print(num2);
            print(num3);
            print(num4);
            print(num5);
            print(num6);
            print(num7);
            print(num8);
            print(num9);
            print(num10);
            } elsif (line1[0] == "PRGM5") {
            print("Found PRGM5");
            # Program4!
            var listname = split(":",datacart[pointer + i + 1]);
            var prgmname = listname[0];
            setprop("controls/CMS/prgm5name",prgmname);
            var letter = "d";
            var data1 = split(":",datacart[pointer + i + 2]);
            var data2 = split(":",datacart[pointer + i + 3]);
            var data3 = split(":",datacart[pointer + i + 4]);
            var data4 = split(":",datacart[pointer + i + 5]);
            var data5 = split(":",datacart[pointer + i + 6]);
            var data6 = split(":",datacart[pointer + i + 7]);
            var data7 = split(":",datacart[pointer + i + 8]);
            var data8 = split(":",datacart[pointer + i + 9]);
            var data9 = split(":",datacart[pointer + i + 10]);
            var data10 = split(":",datacart[pointer + i + 11]);
            var num1 = num(data1[0]); setprop("controls/CMS/e1",num1);
            var num2 = num(data2[0]); setprop("controls/CMS/e2",num2);
            var num3 = num(data3[0]); setprop("controls/CMS/e3",num3);
            var num4 = num(data4[0]); setprop("controls/CMS/e4",num4);
            var num5 = num(data5[0]); setprop("controls/CMS/e5",num5);
            var num6 = num(data6[0]); setprop("controls/CMS/e6",num6);
            var num7 = num(data7[0]); setprop("controls/CMS/e7",num7);
            var num8 = num(data8[0]); setprop("controls/CMS/e8",num8);
            var num9 = num(data9[0]); setprop("controls/CMS/e9",num9);
            var num10 = num(data10[0]); setprop("controls/CMS/e10",num10);
            print("Data read from DTC on PRGM5!");
            print("CMDS PRGM5 Name: "~prgmname);
            print(num1);
            print(num2);
            print(num3);
            print(num4);
            print(num5);
            print(num6);
            print(num7);
            print(num8);
            print(num9);
            print(num10);
            }
        }
    }

    var readsamthreat = func(datacart,pointer) {
        var line1 = split(":",datacart[pointer + 1]);
        var index = 2;
        print("Ammount of circles:");
        print(line1[0]);
        var amnt = num(line1[0]);   
        # The For loop:
        for(var i = 0; i < amnt; i += 1) {
            var name = split(":",datacart[pointer + index]);
            index += 1;
            var lat = split(":",datacart[pointer + index]);
            index += 1;
            var lon = split(":",datacart[pointer + index]);
            index += 1;
            var alt = split(":",datacart[pointer + index]);
            index += 1;
            var color = split(":",datacart[pointer + index]);
            index += 1 ;
            var radius = split(":",datacart[pointer + index]);
            index += 1 ; # Increment it once to read an "END"
            # name, lat, lon, color, radius
            var circleindex = i + 1;
            # Update the new information
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/name",name);
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/lat",lat);
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/lon",lon);
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/alt-meters",alt);
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/color",color);
            setprop("controls/PRF/circles/circle[" ~ circleindex ~ "]/radius-nm",radius);
        }
        var final = split(":",datacart[pointer + index]);
        if (final == "END") {
            setprop("controls/PRF/circles/ammount",amnt);
        }
        print("THREAT command completed");
    }

    # Fileops
    var exportdir = getprop("/sim/fg-home")~"/Export";
    var loadcart = func(dtcpath) {
        print("loading DTC");
        print(dtcpath.getValue()); # has to be getValue
        var data = nil;

        # error detection
        call(func{data=io.readfile(dtcpath.getValue());},nil,var erroronload = []);
        if (size(erroronload)) {
            screen.log.write("Error loading DTC");
            screen.log.write(erroronload[0]);
        } elsif (data != nil) {
        print("DTC.nas: READ");
        print(data);
        var datasplit = split("\n", data);
        print("DATA ENTRIES IN DTC: "~size(datasplit));
        var entries = size(datasplit);
        var canexec = 0;
        for(var i = 0; i < entries; i += 1) {
                var newvector = split(":", datasplit[i]); 
                # Syntax parser
                if (newvector[0] == "RAPTORDTC"){
                    canexec = 1;
                }
                if (canexec == 1){
                if (newvector[0] == "DLINK"){
                    readdatalink(datasplit,i);
                    print("Executed: DLINK");
                }
                if (newvector[0] == "BINGO"){
                    readbingo(datasplit,i);
                    print("Executed: BINGO");
                }
                if (newvector[0] == "THREAT"){
                    readsamthreat(datasplit,i);
                    print("Executed: THREAT");
                }
                if (newvector[0] == "CMDS"){
                    readcmdsdata(datasplit,i);
                    print("Executed: CMDS");
                }
                if (newvector[0] == "SCREENLOG"){
                    readscrlog(datasplit,i);
                    print("Executed: SCREENLOG");
                }
                if (newvector[0] == "DTCDESC"){
                    readdtcdesc(datasplit,i);
                    print("Executed: DTCDESC");
                }
                if (newvector[0] == "KY58"){
                    readsecurevoice(datasplit,i);
                    print("Executed: KY58");
                }
                if (newvector[0] == "MFD"){
                    readmfd(datasplit,i);
                    print("Executed: MFD");
                }
                if (newvector[0] == "SLOTCOORD"){
                    readslot(datasplit,i);
                    print("Executed: SLOTCOORD");
                }
                }
                
                else{
                    print("Unknown command at [line] "~i);
                }
        }
        }
    }
#changedtc = gui.FileSelector.new(callback: loadcart,title: "Select a Data Cartridge (.raptordtc)",button: "Load DTC",dir: exportdir,dotfiles: 1,pattern: ["*.raptordtc"]);

selectnewdtc = func(){
changedtc.open();
}
#selectnewdtc();