# Dual F119-PW-100 Redundant Full Authority Digital Engine Controller for the F-22A Raptor (Scarface 1 - Phoenix)
print("FADEC is booting");
setprop("f22/FADEC/ready",0);
setprop("f22/FADEC/bit",0);
setprop("f22/FADEC/bit-code","0000");

setprop("f22/FADEC/idledet-r",0);
setprop("f22/FADEC/idledet-l",0);

setprop("f22/FADEC/wait-r",0);
setprop("f22/FADEC/wait-l",0);
setprop("f22/FADEC/simple-wait-r",0);
setprop("f22/FADEC/simple-wait-l",0);
setprop("f22/FADEC/fire-r",0);
setprop("f22/FADEC/fire-l",0);

# Power
var battery = getprop("controls/electric/battswitch");
var LT = getprop("controls/engines/engine[0]/throttle");
var RT = getprop("controls/engines/engine[1]/throttle");
setprop("f22/FADEC/init",1);
# Throttle cutoff detents
# setprop("f22/started",1);
# setprop("f22/started",0);
var startrequirements = func() {
    if (getprop("controls/apu/run") == 0 and getprop("fdm/jsbsim/fcs/engine-gen-spin-output") == 0){ # if apu is off and generators not providing power. dont start
        return 0;
    } else {
        return 1;
    }
}

var apurebound = func() {
    if (getprop("controls/apu/run") == 1) {
        emu.timer_apucheck2.start(); # Engage APU Shutoff rebound
    }
}

var noapurebound = func() {
    emu.timer_apucheck2.stop(); # Disable APU Rebound
}

var idledetr = func() {
  if (getprop("f22/throttler") < 0){
    setprop("f22/throttler",0); # Advance the throttle
    setprop("f22/FADEC/idledet-r",1); # Tell FADEC that throttle was engaged
    f22.throttlertimer.start(); # Unlock the throttle from the idle detent, and allow it to move freely across the power band
  }
  elsif (getprop("f22/throttler") != -0.2) {
    f22.throttlertimer.stop();
    setprop("f22/throttler",-0.2); # bring throttle back to off detent
    setprop("f22/FADEC/idledet-r",0); # Tell FADEC that throttle was retarded to the off detent.
  }
}

var idledetl = func() {
  if (getprop("f22/throttlel") < 0){
    setprop("f22/throttlel",0); # Advance the throttle
    setprop("f22/FADEC/idledet-l",1); # Tell FADEC that throttle was engaged
    f22.throttleltimer.start(); # Unlock the throttle from the idle detent, and allow it to move freely across the power band
  }
  elsif (getprop("f22/throttlel") != -0.2) {
    f22.throttleltimer.stop();
    setprop("f22/throttlel",-0.2); # bring throttle back to off detent
    setprop("f22/FADEC/idledet-l",0); # Tell FADEC that throttle was retarded to the off detent.
  }
}



var mainloop = func() {
    var battery = getprop("controls/electric/battswitch");
    if (battery > 1) {
        print("FADEC powered up");
        var init = getprop("f22/FADEC/init");
        if (init != 0) {
            # POST - power on self test
            # the first time FADEC starts up, or a reset has been given 
            print("Init'ing the FADEC Please wait...");
            setprop("f22/FADEC/bit",1);

            # Finished initalisation
            setprop("f22/FADEC/bit",0);
            setprop("f22/FADEC/bit-code","A000");
            setprop("f22/FADEC/ready",1);
            setprop("f22/FADEC/init",0);
        } else {
            # FADEC Controller active
            print("FADEC ONLINE");
            
            # Failure and Fire Detection
            var failfirel = getprop("sim/failure-manager/engines/engine[0]/serviceable");
            var failfirer = getprop("sim/failure-manager/engines/engine[1]/serviceable");
            if (!failfirel) {setprop("f22/FADEC/simple-wait-l",1);}
            if (!failfirer) {setprop("f22/FADEC/simple-wait-r",1);}
            var waitr = getprop("f22/FADEC/wait-r");
            var waitl = getprop("f22/FADEC/wait-l");
            var swaitl = getprop("f22/FADEC/simple-wait-l");
            var swaitr = getprop("f22/FADEC/simple-wait-r");
            var rn1 = getprop("engines/engine[1]/n1");
            var rn2 = getprop("engines/engine[1]/n2");
            var ln1 = getprop("engines/engine[0]/n1");
            var ln2 = getprop("engines/engine[0]/n2");
            # Quadrant controls
            var ldet = getprop("f22/FADEC/idledet-l");
            var rdet = getprop("f22/FADEC/idledet-r");
            var lrun = getprop("engines/engine[0]/running");
            var rrun = getprop("engines/engine[1]/running");
            var sq = startrequirements();

            if (lrun and rrun) {
                apurebound();
                setprop("f22/started",1);
            } else {
                noapurebound();
                setprop("f22/started",0);
            }
            
            # Starts and stops
            # Left engine
            if (lrun == 0) {
                # Left engine not running, check det?
                if (ldet == 1 and waitl != 1 and sq == 1 and swaitl != 1) {
                    # Attempt a start on the left
                    setprop("controls/engines/engine[0]/cutoff",1);
                    setprop("controls/engines/engine[0]/starter",1);
                    if (ln1 > 4 and ln2 > 4) {
                        # Engage the fuel
                        setprop("f22/FADEC/wait-l",1); # Prevent future cutoff
                        setprop("controls/engines/engine[0]/cutoff",0);
                        if (lrun) {
                            print("left engine started");
                        }
                    }
                } else {
                    if (ldet == 0) {
                        setprop("controls/engines/engine[0]/cutoff",1);
                        setprop("controls/engines/engine[0]/starter",0);
                        setprop("f22/FADEC/wait-l",0);
                    }
                }
                # Left engine failure response
                if (swaitl == 1) {
                    # Potentional Fault that prevents engine operation
                    if (!failfirel) {
                        #engfire.lefteng.start();
                        print("FADEC REQUEST EXTINGUISHING!");
                        setprop("controls/engines/engine[0]/starter",0);
                        setprop("controls/engines/engine[0]/cutoff",1);
                    } else {
                        # left engine repaired
                        setprop("controls/engines/engine[0]/cutoff",1);
                        setprop("controls/engines/engine[0]/starter",0);
                        engfire.lefteng.stop();
                        var chance = 0.998; # 0.2% Chance, its hard to reignite an engine when it has halon in it
                        var num2 = rand() < (1-chance);
                        if (num2) {
                            setprop("f22/FADEC/wait-l",0);
                            setprop("f22/FADEC/simple-wait-l",0);
                        }
                    }
                }
            } else {
                # Left engine is running normally.
                setprop("f22/FADEC/wait-l",0);
                setprop("f22/FADEC/simple-wait-l",0);
                # Check if detent was moved back?
                if (ldet == 0) {
                    setprop("controls/engines/engine[0]/cutoff",1);
                }
            }
            # Right Engine
            if (rrun == 0) {
                # Right engine not running, check det?
                if (rdet == 1 and waitr != 1 and sq == 1 and swaitr != 1) {
                    # Attempt a start on the right
                    setprop("controls/engines/engine[1]/cutoff",1);
                    setprop("controls/engines/engine[1]/starter",1);
                    if (rn1 > 4 and rn2 > 4) {
                        # Engage the fuel
                        setprop("f22/FADEC/wait-r",1); # Prevent future cutoff
                        setprop("controls/engines/engine[1]/cutoff",0);
                        if (rrun) {
                            print("right engine started");
                        }
                    }
                } else {
                    if (ldet == 0) {
                        setprop("f22/FADEC/wait-r",0);
                        setprop("controls/engines/engine[1]/cutoff",1);
                        setprop("controls/engines/engine[1]/starter",0);
                    }
                }
                # Right engine failure response
                if (swaitr == 1) {
                    # Potentional Fault that prevents engine operation
                    if (!failfirer) {
                        print("Waiting for pilot to extinguish");
                    } else {
                        # right engine repaired
                        engfire.righteng.stop();
                        setprop("controls/engines/engine[1]/cutoff",1);
                        setprop("controls/engines/engine[1]/starter",0);
                        # Restart chance
                        var chance = 0.998; # 0.8% Chance, its hard to reignite an engine when it has halon in it
                        var num2 = rand() < (1-chance);
                        if (num2) {
                            setprop("f22/FADEC/wait-r",0);
                            setprop("f22/FADEC/simple-wait-r",0);
                        }
                    }
                }
            } else {
                # Right engine is running normally.
                setprop("f22/FADEC/wait-r",0);
                setprop("f22/FADEC/simple-wait-r",0);
                # Check if the detent was moved back
                if (rdet == 0) {
                    setprop("controls/engines/engine[1]/cutoff",1);
                }
            }

        }
    }    
}

theloop = maketimer(0.5,mainloop);
theloop.start();
print("FADEC is online");