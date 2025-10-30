<<< "Sandra Chang A3" >>> ;

// tempo 
100::ms => dur beat; // ~150 BPM (100ms per 16th note)

// reverb
NRev r => dac;
0.25 => r.mix;

// sound 
SndBuf kick  => r;
SndBuf snare => r;
SndBuf clap  => r;
SndBuf hihatShort => r;
SndBuf hihatLong  => r;
SndBuf cowbell => r;
SndBuf stereoFX => r;
SndBuf click[5];

// assign file paths
me.dir() + "kick_01.wav"      => kick.read;
me.dir() + "snare_02.wav"     => snare.read;
me.dir() + "clap_01.wav"      => clap.read;
me.dir() + "hihat_01.wav"     => hihatShort.read;
me.dir() + "hihat_02.wav"     => hihatLong.read;
me.dir() + "cowbell_01.wav"   => cowbell.read;
me.dir() + "stereo_fx_03.wav" => stereoFX.read;

for (0 => int i; i < 5; i++) {
    me.dir() + "click_" + (i+1) + ".wav" => click[i].read;
}

// state
0 => int barCount;
0 => int breakdown; // 0 = normal groove, 1 = breakdown mode

// main loop
while(true)
{
    if(breakdown == 0) {
        // noraml 
        0 => kick.pos;
        1.0 => kick.gain;
        
        if(barCount % 4 == 2) { 0 => snare.pos; 0.8 => snare.gain; }
        if(barCount % 8 == 2) { 0 => clap.pos; 0.7 => clap.gain; }
        if(barCount % 2 == 1) { 0 => hihatShort.pos; 0.5 => hihatShort.gain; }
        if(barCount % 16 == 0) { 0 => hihatLong.pos; 0.4 => hihatLong.gain; }
        
        // glitchy clicks on some beats
        if(barCount % 4 == 0) {
            Math.random2(0,4) => int which;
            0 => click[which].pos;
            0.5 => click[which].gain;
        }
        
        // dark fx every 32 beats
        if(barCount % 32 == 0) {
            0 => stereoFX.pos;
            0.5 => stereoFX.gain;
        }
        
        // after 64 beats ? enter breakdown
        if(barCount > 0 && barCount % 64 == 0) {
            <<< ">>> BREAKDOWN START <<<" >>>;
            1 => breakdown;
        }
    } 
    else {
        // breakdown
        if(barCount % 2 == 0) { 0 => hihatShort.pos; 0.6 => hihatShort.gain; }
        if(barCount % 8 == 0) { 0 => hihatLong.pos; 0.4 => hihatLong.gain; }
        
        // all 5 clicks sequenced rapidly
        if(barCount % 2 == 0) {
            for(0 => int i; i < 5; i++) {
                if(Math.random2(0,1) == 1) {
                    0 => click[i].pos;
                    0.4 => click[i].gain;
                }
            }
        }
        
        // fx swirl every 16
        if(barCount % 16 == 0) {
            0 => stereoFX.pos;
            0.6 => stereoFX.gain;
        }
        
        // after 32 beats of breakdown ? back to groove
        if(barCount % 32 == 0) {
            <<< "<<< DROP BACK IN! >>>" >>>;
            0 => breakdown;
        }
    }
    
    // advance time
    beat => now;
    barCount++;
}
