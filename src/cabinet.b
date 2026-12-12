/* sdl2 cabinet. all offsets are for little endian, 64 bit linux. */
win 0; ren 0; canvas 0; audio 0;
full 0; scan 0; muted 0; focused 1;
frames 0; limit 0; scripted 0; deadline 0; freq 0;
records[3]; pref 0; path[512]; temp[512];
phase[8]; step[8]; left[8]; length[8]; kind[8];
noise 105601; frac 0;
capture 0; capframe 180; pixels[36864];
palette[] 0, 3684408, 9474192, 3211056, 16771840, 56063, 16724016, 16777215, 25744;
font[]
    15629733422, 15170933124, 33558693422, 32247317566, 2247698626, 32247857695,
    15621636622, 8866891839, 15621113390, 15067498030, 18842895918, 32801506878,
    15620129326, 32801080894, 33840644639, 17734517279, 16695149102, 18842895921,
    15170932878, 13507823687, 18879369809, 33840185872, 18842572657, 18842507057,
    15621211694, 17734518334, 14585218606, 18879563326, 32247333391, 4433514655,
    15621211697, 4648912433, 19182306865, 18834663985, 4433521201, 33831389247,
    4299228718;
ships[]
    ".....+.....", "....+++....", "....+++....",
    "..+++++++..", "..+++++++..", "+++++++++++",
    "+++++++++++", "++.......++", "...........",
    "..+.....+..", "...+...+...", "..+++++++..",
    ".++@+++@++.", "+++++++++++", "++.+++++.++",
    "+.+.....+.+", "...+...+...", "..+.....+..",
    ".....+.....", "...+++++...", "..++@+@++..",
    ".+++++++++.", "+++.....+++", ".+++.++.++.",
    "...+++++...", "..+.....+..", ".+.......+.",
    ".++.....++.", "++.+...+.++", ".+++++++++.",
    "..+@+++@+..", "...+++++...", "..++.+.++..",
    ".++..+..++.", ".+.......+.", "...........",
    "....+++....", "..+++++++..", ".+++@@@+++.",
    "+++.+++.+++", "+++++++++++", "..+++++++..",
    "...+.+.+...", "..+..+..+..", "...........",
    "+.........+", "++.......++", ".++.....++.",
    "..+++++++..", "...@+@+@...", "..+++++++..",
    ".++..+..++.", "++...+...++", ".....+.....",
    "...+++++...", ".+++++++++.", "++@+++++@++",
    "+++++.+++++", ".+++++++++.", "..+.....+..",
    ".++.....++.", "++.......++", "...........";
flagship[]
    ".................+++++++.................",
    ".............+++++++++++++++.............",
    ".........++++++++++@++++++++++...........",
    ".......++++++++++@@@@@++++++++++.........",
    ".....++++++++++++@@@@@++++++++++++.......",
    "...+++++++++++++++@@@+++++++++++++++.....",
    "..+++++++++++++++++++++++++++++++++++++..",
    ".++++++@@+++++++++++++++++++++@@+++++++.",
    "+++++++++++++++++++++++++++++++++++++++++",
    "+++++++++++++++###########+++++++++++++++",
    "..+++++++++++++++++++++++++++++++++++++..",
    "....+++++++..+++++++++++++..+++++++......",
    ".....+++++.....+++++++++.....+++++.......",
    "......+++.......+++++++.......+++........",
    ".......+.........+++++.........+.........",
    ".................+...+...................",
    "..................#.#....................";

/* memcpy avoids an unaligned word read past the end of a string. */
byte(p, i) {
    auto n;
    n = 0;
    memcpy(&n, p + i, 1);
    return(n & 255);
}

ink(c) {
    extrn ren, palette;
    auto rgb;
    if ((c < 0) | (c > 8)) c = 7;
    rgb = palette[c];
    SDL_SetRenderDrawColor(ren, (rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255, 255);
}

/* SDL_Rect: two packed pairs of signed 32 bit ints. */
rectwords(r, x, y, w, h) {
    r[0] = (x & 4294967295) | ((y & 4294967295) << 32);
    r[1] = (w & 4294967295) | ((h & 4294967295) << 32);
}

cabrect(x, y, w, h, c) {
    extrn ren;
    auto r[2];
    if ((w <= 0) | (h <= 0)) return(0);
    rectwords(r, x, y, w, h);
    ink(c);
    SDL_RenderFillRect(ren, r);
}

cabbox(x, y, w, h, c) {
    extrn ren;
    auto r[2];
    if ((w <= 0) | (h <= 0)) return(0);
    rectwords(r, x, y, w, h);
    ink(c);
    SDL_RenderDrawRect(ren, r);
}

glyph(x, y, c, color, s) {
    extrn font;
    auto n, r, k, bits, col;
    if (c == 32) return(0);
    n = 36;
    if ((c >= 48) & (c <= 57)) n = c - 48;
    if ((c >= 65) & (c <= 90)) n = c - 55;
    if ((c == 45) | (c == 47) | (c == 60) | (c == 62)) {
        r = 0;
        while (r < 7) {
            col = 3 - r;
            if (col < 0) col = -col;
            if (c == 62) col = 4 - col;
            if (c == 47) col = 4 - r * 5 / 7;
            if (c == 45) {
                if (r == 3) cabrect(x, y + 3*s, 5*s, s, color);
            } else cabrect(x + col*s, y + r*s, s, s, color);
            r = r + 1;
        }
        return(0);
    }
    bits = font[n];
    r = 0;
    while (r < 7) {
        k = 0;
        while (k < 5) {
            if (bits & (16 >> k)) cabrect(x+k*s, y+r*s, s, s, color);
            k = k + 1;
        }
        bits = bits >> 5;
        r = r + 1;
    }
}

cabtext(x, y, p, c, s) {
    auto i, ch;
    i = 0;
    ch = byte(p, i);
    while (ch) {
        glyph(x, y, ch, c, s);
        x = x + 6*s;
        i = i + 1;
        ch = byte(p, i);
    }
}

cabnum(x, y, n, digits, c) {
    auto i, m;
    if ((digits < 1) | (digits > 15)) return(0);
    i = 0; m = 1;
    while (i < digits) { m = m*10; i = i+1; }
    if (n < 0) n = 0;
    if (n >= m) n = m-1;
    while (digits > 0) {
        digits = digits - 1;
        glyph(x+digits*6, y, 48+n%10, c, 1);
        n = n/10;
    }
}

cabsprite(id, x, y, color, frame) {
    extrn ships, flagship;
    auto r, k, h, w, row, ch, c;
    if (id == 8) {
        cabrect(x-4, y-5, 9, 11, color);
        cabrect(x-3, y-4, 7, 9, 0);
        ch = 80;
        if (frame == 0) ch = 82;
        if (frame == 1) ch = 83;
        glyph(x-2, y-3, ch, color, 1);
        return(0);
    }
    if ((id < 0) | (id > 7)) return(0);
    h = 9; w = 11;
    if (id == 7) { h = 17; w = 41; }
    r = 0;
    while (r < h) {
        if (id == 7) row = flagship[r];
        else row = ships[id*9+r];
        k = 0;
        ch = byte(row, k);
        while ((k < w) & (ch != 0)) {
            c = color;
            if ((ch == 64) & (id == 0)) c = 7;
            if (ch == 35) {
                c = 6;
                if (frame) c = 4;
            }
            if ((ch == 43) | (ch == 64) | (ch == 35)) {
                if (!((id > 0) & (id < 7) & (r == 8) & (!frame)))
                    cabrect(x-w/2+k, y-h/2+r, 1, 1, c);
            }
            k = k+1;
            if (k < w) ch = byte(row,k);
        }
        r = r+1;
    }
}

/* queued mono s16, no callback or floating point. */
hz[] 880, 320, 90, 55, 180, 460;
ms[] 55, 45, 125, 350, 220, 150;

cabsound(a) {
    extrn audio, muted, phase, step, left, length, kind, hz, ms;
    auto i, slot;
    if ((!audio) | muted | (a < 0) | (a > 5)) return(0);
    slot = 0; i = 1;
    while (i < 8) {
        if (left[i] < left[slot]) slot = i;
        i = i+1;
    }
    phase[slot] = 0;
    step[slot] = hz[a]*131072/22050;
    left[slot] = ms[a]*22050/1000;
    length[slot] = left[slot]; kind[slot] = a;
}

soundframe() {
    extrn audio, muted, phase, step, left, length, kind, noise, frac;
    auto buf[92], i, k, n, v, f, bit, amp, word;
    if ((!audio) | muted) return(0);
    /* don't build an unbounded queue if the device stalls */
    if ((SDL_GetQueuedAudioSize(audio) & 4294967295) > 4410) return(0);
    frac = frac + 22050;
    n = frac/60; frac = frac%60;
    i = 0; word = 0;
    while (i < n) {
        v = 0; k = 0;
        while (k < 8) {
            if (left[k]) {
                phase[k] = (phase[k]+step[k]) & 4294967295;
                f = kind[k];
                if ((f == 0) & (step[k] > 18000)) step[k] = step[k]-160;
                if (f == 5) step[k] = step[k]+75;
                /* lfsr, xor written using and/or */
                bit = (0-(noise & 1)) & 2149580803;
                noise = ((noise >> 1) | bit) - ((noise >> 1) & bit);
                bit = (phase[k] >> 16) & 1;
                if ((f == 2) | (f == 3)) bit = noise & 1;
                amp = 2100*left[k]/length[k];
                if (bit) v = v+amp;
                else v = v-amp;
                left[k] = left[k]-1;
            }
            k = k+1;
        }
        word = word | ((v & 65535) << ((i%4)*16));
        if (((i%4) == 3) | (i == n-1)) { buf[i/4] = word; word = 0; }
        i = i+1;
    }
    SDL_QueueAudio(audio, buf, n*2);
}

readscore() {
    extrn records, pref, path, temp;
    auto f, i, v;
    if (!pref) return(0);
    if ((snprintf(path,4096,"%srecords.txt",pref) & 4294967295) >= 4096) { path[0] = 0; return(0); }
    if ((snprintf(temp,4096,"%srecords.tmp",pref) & 4294967295) >= 4096) { temp[0] = 0; return(0); }
    f = fopen(path,"r");
    if (!f) return(0);
    i = 0;
    while (i < 3) {
        v = 0;
        if ((fscanf(f,"%lld",&v) & 4294967295) == 1) {
            if ((v >= 0) & (v <= 999999999)) records[i] = v;
        }
        i = i+1;
    }
    fclose(f);
}

cabload(a) {
    extrn records;
    if ((a < 0) | (a > 2)) return(0);
    return(records[a]);
}

cabsave(a, score) {
    extrn records, pref, path, temp, limit;
    auto f, ok;
    if ((a < 0) | (a > 2)) return(0);
    if (score <= records[a]) return(0);
    records[a] = score;
    if ((!pref) | limit | (!byte(path,0)) | (!byte(temp,0))) return(0);
    f = fopen(temp,"w");
    if (!f) return(0);
    ok = fprintf(f,"%lld*n%lld*n%lld*n",records[0],records[1],records[2]);
    if (fclose(f) & 4294967295) ok = 0;
    if ((ok & 4294967295) < 2147483648) {
        if (ok) {
            if (!(rename(temp,path) & 4294967295)) return(0);
        }
    }
    remove(temp);
}

cabclose() {
    extrn win, ren, canvas, audio, pref;
    if (audio) SDL_CloseAudioDevice(audio);
    if (canvas) SDL_DestroyTexture(canvas);
    if (ren) SDL_DestroyRenderer(ren);
    if (win) SDL_DestroyWindow(win);
    if (pref) SDL_free(pref);
    SDL_Quit();
}

cabopen() {
    extrn win, ren, canvas, audio, pref, limit, scripted, deadline, freq, left, capture, capframe;
    auto p, flags, spec[4], i;
    p = getenv("RAID_TEST_FRAMES");
    if (p) {
        limit = atoi(p) & 4294967295;
        if (limit > 10000000) limit = 0;
    }
    scripted = getenv("RAID_TEST_PLAY") != 0;
    capture = getenv("RAID_CAPTURE");
    p = getenv("RAID_CAPTURE_FRAME");
    if (p) capframe = atoi(p) & 4294967295;
    SDL_SetMainReady();
    if (SDL_Init(33) & 4294967295) return(0);
    SDL_SetHint("SDL_RENDER_SCALE_QUALITY", "0");
    flags = 32;
    if (limit) flags = flags | 8;
    win = SDL_CreateWindow("raid",805240832,805240832,768,864,flags);
    if (win) {
        ren = SDL_CreateRenderer(win,-1,10);
        if (!ren) ren = SDL_CreateRenderer(win,-1,9);
    }
    if (ren) canvas = SDL_CreateTexture(ren,372645892,2,256,288);
    if (!canvas) {
        puts(SDL_GetError()); cabclose(); return(0);
    }
    SDL_SetWindowMinimumSize(win,256,288);
    if (!limit) { pref = SDL_GetPrefPath("raid","raid"); readscore(); }
    /* SDL_AudioSpec (32 bytes): freq, format, channels, samples, callback. */
    if (!(SDL_InitSubSystem(16) & 4294967295)) {
        spec[0] = 422281184564770;
        spec[1] = 512; spec[2] = 0; spec[3] = 0;
        audio = SDL_OpenAudioDevice(0,0,spec,0,0) & 4294967295;
        if (audio) SDL_PauseAudioDevice(audio,0);
    }
    i = 0; while (i < 8) { left[i] = 0; i = i+1; }
    freq = SDL_GetPerformanceFrequency();
    deadline = SDL_GetPerformanceCounter();
    return(1);
}

cabframe() {
    extrn win, audio, full, scan, muted, focused, frames, limit, scripted, deadline, freq;
    auto e[8], now, ms, taps, k, p, t, bits, pauseevent, quit;
    frames = frames+1;
    if (limit) {
        if (frames > limit) return(-1);
        if (!scripted) return(0);
        if (frames == 1) return(32);
        if ((frames == 300) | (frames == 360)) return(64);
        bits = 16;
        if ((frames/90)%2) bits = bits|1;
        else bits = bits|2;
        if (!(frames%200)) bits = bits|256;
        return(bits);
    }
    now = SDL_GetPerformanceCounter();
    while (now < deadline) {
        ms = (deadline-now)*1000/freq;
        if (ms > 1) SDL_Delay(ms-1);
        else SDL_Delay(1);
        now = SDL_GetPerformanceCounter();
    }
    if (now-deadline > freq/10) deadline = now;
    deadline = deadline+freq/60;
    taps = 0; pauseevent = 0; quit = 0;
    while (SDL_PollEvent(e) & 4294967295) {
        t = e[0] & 4294967295;
        if (t == 256) quit = 1;
        if (t == 512) {
            k = (e[1] >> 32) & 255;
            if (k == 13) { focused = 0; pauseevent = 1; }
            if (k == 12) focused = 1;
        }
        if ((t == 768) & (!((e[1] >> 40) & 255))) {
            k = (e[2] >> 32) & 4294967295;
            if (k == 1073741891) quit = 1;
            if (k == 1073741892) {
                full = !full;
                SDL_SetWindowFullscreen(win,full*4097);
            }
            if (k == 1073741883) scan = !scan;
            if (k == 109) {
                muted = !muted;
                if (audio) { SDL_ClearQueuedAudio(audio); SDL_PauseAudioDevice(audio,muted); }
            }
            if ((k == 13) | (k == 1073741912)) taps = taps|32;
            if (k == 112) taps = taps|64;
            if (k == 27) taps = taps|128;
            if ((k == 120) | (k == 1073742049) | (k == 1073742053)) taps = taps|256;
        }
    }
    if (quit) return(-1);
    bits = 0;
    if (focused) {
        bits = taps; p = SDL_GetKeyboardState(0);
        if (byte(p,80) | byte(p,4)) bits = bits|1;
        if (byte(p,79) | byte(p,7)) bits = bits|2;
        if (byte(p,82) | byte(p,26)) bits = bits|4;
        if (byte(p,81) | byte(p,22)) bits = bits|8;
        if (byte(p,44) | byte(p,29)) bits = bits|16;
    }
    if (pauseevent) bits = bits|512;
    return(bits);
}

cabclear(a) {
    extrn ren, canvas;
    SDL_SetRenderTarget(ren,canvas);
    ink(a); SDL_RenderClear(ren);
}

grabframe() {
    extrn ren, pixels, capture;
    auto surf, file;
    if (SDL_RenderReadPixels(ren,0,372645892,pixels,1024) & 4294967295) return(0);
    surf = SDL_CreateRGBSurfaceWithFormatFrom(pixels,256,288,32,1024,372645892);
    if (!surf) return(0);
    file = SDL_RWFromFile(capture,"wb");
    if (file) SDL_SaveBMP_RW(surf,file,1);
    SDL_FreeSurface(surf);
}

cabpresent() {
    extrn ren, canvas, scan, frames, capture, capframe;
    auto r[2], w, h, scale, dw, dh, dx, dy, y;
    if ((capture != 0) & (frames == capframe)) grabframe();
    SDL_SetRenderTarget(ren,0);
    ink(0); SDL_RenderClear(ren);
    w = 0; h = 0;
    SDL_GetRendererOutputSize(ren,&w,&h);
    if ((w > 0) & (h > 0)) {
        scale = w/256;
        if (h/288 < scale) scale = h/288;
        if (scale >= 1) { dw = 256*scale; dh = 288*scale; }
        else {
            if (w*288 < h*256) { dw = w; dh = w*288/256; }
            else { dh = h; dw = h*256/288; }
        }
        dx = (w-dw)/2; dy = (h-dh)/2;
        rectwords(r,dx,dy,dw,dh);
        SDL_RenderCopy(ren,canvas,0,r);
        if (scan & (scale >= 2)) {
            SDL_SetRenderDrawBlendMode(ren,1);
            SDL_SetRenderDrawColor(ren,0,0,0,55);
            y = dy+scale-1;
            while (y < dy+dh) {
                SDL_RenderDrawLine(ren,dx,y,dx+dw-1,y);
                y = y+scale;
            }
            SDL_SetRenderDrawBlendMode(ren,0);
        }
    }
    SDL_RenderPresent(ren);
    soundframe();
}
