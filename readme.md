# CYD Based Cart Scale for Food Pantry and Food Rescue organizations

This is a project to create a simple and inexpensive scale for measuring food donations at free food providers, done initially for the Lebanon Ohio Food Pantry, and volunteers with very sore backs. These
organizations have a need to weigh donations and purchases for reporting and record keeping. 

The value here is that instead of loading up a cart or dolly from the truck, bringing it in, 
then unloading each box from the cart to the scale, then back to a cart, you can simply 
load up the cart, wheel it onto this scale, measure the weight all at once (there are buttons
to chose a cart tare or a dolly tare or a traditional tare setting), and wheel it on back
for stocking. 

The CYD is "Cheap Yellow Display", and is an inexpensive ESP32 based development board with built in touch screen that is widely available and well supported by hobbyists such as myself.

This is a work in progress, documentation will be updated once it is matured. The code works now though.

![Alt text](mounted_display.jpg "Image of scale display enclosure mounted on wall in food pantry")
![Alt text](scale_with_cart.jpg "Image of cart on weighing platform in food pantry")

## Hardware

## Display, touchscreen, and compute module:

```
      https://www.amazon.com/dp/B0D93MBWC2
      Hosyond 3.5 320x480 Touch Screen ESP32 Display with WiFi+BT, ST7796U Driver LCD TFT Screen Module for Arduino IoT
      https://www.lcdwiki.com/res/E32R35T/3.5inch_E32R35T_E32N35T_MicroPython_Demo_Instructions.pdf
      https://www.lcdwiki.com/3.5inch_ESP32-32E_Display
      Micropython library pulled from board demo library, and slightly extended by me to include a "big LED number" capability
```

## Strain gauges
```
      https://www.amazon.com/dp/B07B4DNJ2L
      4 x 50kg Load Cell Half Bridge Strain Gauge Weight Sensor + 1x HX711 Module
      Which included the HX711 sensor
      https://github.com/SergeyPiskunov/micropython-hx711/tree/master

      That should support a total of 200kg weight, which is about 440 lbs.  That is more than a human should be moving at once, so it should 
      be fine.  Don't drive a forklift or big pallat jack on it though, or it will never be the same.
```

## Other Info

I used 3d printed strain gauge holders from Thingiverse scaled up by 1%, and screwed into the platform.
https://www.thingiverse.com/thing:4594801

The enclosure for this is published here:
https://www.thingiverse.com/thing:7441530


Right now it is prototyped in human (and occasionally cat) size out of 3/4 oriented strand board.  I will update with what I was able to
work out at scale when I work it out.  I would like to start with wood, but I can weld, and honestly metal probably makes more sense for
something to be thin (so you can wheel the cart onto it) and still rigid enough.  I an thinking anchor it to a wall with a hinge so it can
be set down for deliveries, but then raised out of the way so it is not a trip hazzard the rest of the time.  Ideally, it would be mounted
inset into the floor, but that isn't going to be an option in a lot of places (including the 200 year old "Normal School" Lebanon Ohio uses).


```
              G1     G3
              G2     G4
```

I modelled a 3d case, but Claude did a better one.  I will post it on thingiverse when it is sorted, email me if you want it before then.  

Another nice thing about this board was that it has very detailed dimensional drawings: https://www.lcdwiki.com/res/E32R35T/E32R35T_Size.pdf

This meant Claude was able to consume these directly and did a nifty job of designing an enclosure.

## Wiring things up (CYD = Cheap Yellow Display ESP32 board I2C)

For connectors between the scale and the CYD, I used some RJ45 sockets with header pins on both ends, so that I can simply use (or crimp new) ethernet 
cables for the connection. This is not the cheapest approach, it adds $4 per cart for the two needed connectors, plus the cost of the ethernet cable.  
But it is a huge time saver over fussing with other ribbon cable options, they are twisted pair so fairly noise resistant, and they are field replaceble 
at 2am after somebody drives a cart over it and cuts a conductor.  It also leaves another 4 pins available for future projects.  I keep a pile of 
them in a drawer.

I used these, and that is what the case is modeled for: https://www.amazon.com/dp/B0B2P9C3DK?th=1

My hookup is therefore as follows.

```

        CYD                RJ-45 Socket     HX711
    =======================================================
        3.3V (Red)              1         VCC (Red)
        SDA/IO32 (Black)        2         Data (Orange)
        SCL/IO25 (Yel)          3         Clk (White)
        Gnd (Grn)               4         Gnd (Black)
```

Wiring things up (HX711 to 4x half bridge strain gauges)
```

    Hx711       Strain Gauge      Strain Gauge
   ============================================
     E-           G1-Red
     A+           G2-Red
     A-           G3-Red
     E+           G4-Red
                  G1-Black          G3-BLack
                  G3-White          G4-White
                  G4-Black          G2-Black
                  G1 White          G2-White
```


## Setting up the CYD

To set up my CYD board with the micropython environment:

- Windows CMD
- pip install esptool
- python -m esptool to run it
- Download the bin file from  MicroPython - Python for microcontrollers
- python -m esptool --port COM4 --baud 961200 write_flash 0x1000 ESP32_GENERIC-20260824-v1.29.0.bin 
- (Device manager to find com port, and I used cygwin bash, but git bash and windows cmd would probably work fine)
- Then it showed up automatically when I restarted visual studio

I had to set up a Visual Code extension (micropico).  Thonny was nice also, but I spend a lot of time in Visual Studio Code,
and it is pretty impressive.

In a new visual studio code folder, ctrl-+shift+P, the type micropico, then select initialize MicroPico project.

## Tare Concepts

This is a little wonky, but I think useful.  There are really 4 tares in play here, and all can matter.

1) The true raw sensor tare for the assembled scale and all the bits of it that are non optional.  Basically, what the thing weighs with nothing on it after you have built it with the sensors you have.
2) An additional optional tare that gets applied like the raw sensor tare above, but that includes "something else" on the scale.  So if you stand on it, and set that value as the tare, then you can pick up a box and get back on it and you will be seeing the weight of just the box.
3) A preset tare for the shopping carts the food pantry uses that is simply applied on top of the sensor tare set at boot up.
4) A second preset tare for the dollies.

What this means is that for normal use, you just boot the thing up, go fill your cart from the truck, wheel it onto the platform, hit the "Cart" button so it turns red, and you now have the weight of what is in the cart displayed.  Or if you are using the dolly, hit the dolly button (which turns the cart button back off if it is on), and you know the weight of the stuff in the dolly.  Click them both off if you just want to put a box on the platform.  And if you have some weird cart, just put it on the platform empty and hit the "Tare" button and it will set the weight of that empty cart as "Zero", so when you come back with something in it you are weighing what is in it but
not the cart.

So super flexible if needed, but super simple otherwise, as volunteers aren't there to play with your scale, they are there to get work done and serve people.

## Physical platform for load cells

There are four of them needed, and they have to be completely between the platform and the floor beneath it, with the weight fairly evenly distributed.

I made mine out of 1" steel tubing, which is reasonably economical and available from your local big box store or Rural King or similar.  It is strong enough to span the 
length of a cart without damage or excessive flex, but still pretty light. I made mine in a window pattern (I forgot to take photos, I will go get some and add them later) with the 1" box tube around the perimeter, and 1/2 inch box tube making a cross in the middle for more strength, which also lets me inset a 3/4 plywood platform held captive in there and then sticking up 1/4" above the steel frame.  That puts the whole height of the platform at around 1.5 inches off the floor (1" square tube, 1/4 load cell thickness, 1/4 of the plywood above the tube).  That is elegant and low, and meant the ramp to get the cart on it only has to reach 1.5" elevation.  But it means you have to weld, which is awesome if you have access to a welder.  It took a lot longer to fabricate than I thought though (I have a TIG unit, and I can make strong welds, but incredibly slowly because I am not very experienced).  It could be simplified and strengthened by just putting three of same 1" square tubes along the long axis (48 inches I think), then the same 1" tube across each end on the short axis (I think I settled on 30 inches).  Basically, comfortable dimensions to wheel your cart up there without a lot of care keeping everything lined up.  This means the ramp would have to be a bit higher, but I don't think that would be much of an issue now that I have tried mine.  Just make the ramp longer.

If you don't have access to a welder, it would be easy enough to make the platform out of 2x4's, and frankly, way faster and way easier.  The only downside would be that the 2x4's would have to be on the wider axis to span that space, so if you used half inch plywood for the deck, it would be 4 inches tall.  That is getting tall, but again, it probably just means you need a longer ramp, so if you aren't REALLY tight for space (we were), I would use that approach.  

I fabricated the ramp out of a single 2x10, gluing a 3/4 strip on one end, then running it through a planer repeatedly, then cutting off the strip afterwards. It took a while but worked great.  A longer ramp could be easily made out of more of the plywood and supports underneath, which would ALSO be easier because you could do it all with a table saw or circular saw and you don't need a planer. 

Remember the load cells need to see all the weight, so the ramp needs to have some float relative to the platform.  I thought about magnets, but I just used that clear thick flexy removable two sided tape initially, and that is working decently, but I think it is messing up the readings a little.  So I have to revisit that.  I will probably switch to the magnets. You could have slotted toggles as well so it can float vertically but still be basically attached, or just two sided tape the ramp to the floor if the scale never moves.  For our situation, it works well to be able to slide the platform into the middle of the hallway while bringing in food, then slide it back to the side when service starts.  

## Real world experience so far

Its been in use two days as I write this.  It is saving an enormous amount of time and muscle. Instead of wheeling in a cart, moving each box from the cart to the scale, then moving the box from the scale to another cart, you just tare out the cart before you fill it, then load it with all the same stuff (we record dairy vs produce vs shelf stable separately), wheel the cart up there, write down the number, then wheel the same cart back to where you stock it. 

The RJ45 cord was already kicked out once, proving that strategy was wise.  When that happens, the device just fails to finish the tare reading.   In my case it was because the old ethernet cable I grabbed to use happened to have a weak plastic locking tab thingy.  They just put it back in and taped it.

The original calibration I did on a clean perfectly level concrete floor didn't translate perfectly to a food pantry with a vinyl floor in a 200+ year old building with old wooden floors that haven't been level since the internal combustion engine was patented (literally).  Plus I taped on the ramp, which I am sure didn't help. But if you side the platform out towards the middle of the hallway where it is more level, and where the ramp is probably hanging more instead of supporting the platform, it was within 5 or 10 pounds on a 300 pound load.  I will go back up with the laptop and calibrate that back out, but that is likely more than good enough already. 

I also originally got the static tare factors wrong.  Our carts are 52 lbs, and our dolly is 18 lbs.  So those have been adjusted in the source, but you may want to change them as needed.