/* raid. positions are in quarter pixels. */

clamp(n, lo, hi) {
    if (n < lo) return(lo);
    if (n > hi) return(hi);
    return(n);
}

near(x, y, a, b, w, h) {
    return(((x > (a - w)) & (x < (a + w))) &
           ((y > (b - h)) & (y < (b + h))));
}

/* triangle wave, -16 to 16 */
tri(n) {
    n = n % 64;
    if (n < 32) return(n - 16);
    return(48 - n);
}

/* prng */
roll(n) {
    return(((n * 48271) % 2147483647));
}

main() {
    auto mode, state, oldstate, resume, keys, edge, last, running, tick, age;
    auto score, best, record, wave, stage, lives, nextlife, chain, combo;
    auto px, py, vx, inv, cool, charge, pulse, rapid, shield, flash;
    auto spawn, remain, total, alive, delay, boss, bossmax, bossx, bossy;
    auto escaped, kills, breach;
    auto rng, i, j, k, n, x, y, hit, slot, color, dir;
    auto lootx, looty, loot, loottime, firetime, banner, bonus;
    auto ex[32], ey[32], ev[32], ek[32], eh[32], ea[32];
    auto sx[24], sy[24], sv[24];
    auto bx[64], by[64], bv[64], bw[64];
    auto fx[96], fy[96], fdx[96], fdy[96], ft[96], fc[96];
    auto starsx[24], starsy[24], starv[24];

    if (!cabopen()) return(1);
    best = cabload(0);
    mode = 0;
    state = 0;
    rng = 1981;
    running = 1;
    i = 0;
    while (i < 24) {
        rng = roll(rng);
        starsx[i] = (rng % 248) + 4;
        rng = roll(rng);
        starsy[i] = rng % 240;
        starv[i] = 1 + (i % 3);
        i = i + 1;
    }

    i = 0;
    while (i < 96) { ft[i] = 0; i = i + 1; }

    while (running) {
        keys = cabframe();
        if (keys < 0) running = 0;
        if (running) {
            edge = keys - (keys & last);
            last = keys;
            tick = tick + 1;
            oldstate = state;

            /* title and pause */
            if (oldstate == 0) {
                score = 0; record = 0; lives = 0; charge = 0; combo = 1;
                wave = 0; rapid = 0; shield = 0;
                if (edge & 1) mode = (mode + 2) % 3;
                if (edge & 2) mode = (mode + 1) % 3;
                best = cabload(mode);
                if (edge & 32) {
                    score = 0;
                    record = best;
                    wave = 1;
                    lives = 3;
                    if (mode == 1) lives = 1;
                    if (mode == 2) lives = 5;
                    nextlife = 6000;
                    charge = 2;
                    chain = 0;
                    combo = 1;
                    px = 512;
                    py = 960;
                    vx = 0;
                    rapid = 0;
                    shield = 0;
                    pulse = 0;
                    state = 1;
                    banner = 100;
                    delay = 0;
                    cabsound(5);
                }
            }
            if (oldstate == 4) {
                if (edge & 64) state = resume;
                if (edge & 32) state = resume;
                if (edge & 128) {
                    if (score > record) cabsave(mode, score);
                    state = 0;
                }
            }
            if (oldstate == 5) {
                if (edge & 32) state = 0;
                if (edge & 128) state = 0;
            }
            if ((oldstate == 2) | (oldstate == 1) | (oldstate == 3)) {
                if (edge & 576) {
                    resume = oldstate;
                    state = 4;
                }
                if (edge & 128) {
                    if (score > record) cabsave(mode, score);
                    state = 0;
                }
            }

            /* reset the field, not the score */
            if (state == 1) {
                if (banner == 100) {
                    age = 0;
                    spawn = 20;
                    firetime = 65;
                    stage = ((wave - 1) % 8) + 1;
                    total = 12 + (stage * 3) + clamp((wave / 8) * 2, 0, 12);
                    remain = total;
                    alive = 0;
                    escaped = 0; kills = 0; breach = 0;
                    boss = 0;
                    bossmax = 0;
                    if ((stage == 4) | (stage == 8)) {
                        remain = 0;
                        bossmax = 18 + (wave * 3);
                        boss = bossmax;
                        bossx = 512;
                        bossy = 176;
                    }
                    loot = 0;
                    inv = 105;
                    cool = 0;
                    flash = 0;
                    i = 0;
                    while (i < 32) { eh[i] = 0; i = i + 1; }
                    i = 0;
                    while (i < 24) { sv[i] = 0; i = i + 1; }
                    i = 0;
                    while (i < 64) { bv[i] = 0; i = i + 1; }
                    i = 0;
                    while (i < 96) { ft[i] = 0; i = i + 1; }
                }
                banner = banner - 1;
                if (banner == 0) state = 2;
            }

            if (state == 2) {
                age = age + 1;
                if (inv > 0) inv = inv - 1;
                if (rapid > 0) rapid = rapid - 1;
                if (pulse > 0) pulse = pulse - 1;
                if (flash > 0) flash = flash - 1;
                if (cool > 0) cool = cool - 1;
                if (chain > 0) chain = chain - 1;
                if (chain == 0) combo = 1;

                /* steering */
                dir = 0;
                if (keys & 1) dir = dir - 1;
                if (keys & 2) dir = dir + 1;
                if (dir) vx = clamp(vx + (dir * 3), -12, 12);
                else vx = (vx * 2) / 3;
                px = clamp(px + vx, 32, 988);
                if (keys & 4) py = py - 8;
                if (keys & 8) py = py + 8;
                py = clamp(py, 760, 1000);
                if (((keys & 16) != 0) & (cool == 0)) {
                    i = 0;
                    while ((i < 24) & (cool == 0)) {
                        if (sv[i] == 0) {
                            sx[i] = px;
                            sy[i] = py - 24;
                            sv[i] = 24;
                            cool = 9;
                            if (rapid) cool = 4;
                            cabsound(0);
                        }
                        i = i + 1;
                    }
                }
                /* clear the bullets */
                if (((edge & 256) != 0) & (charge > 0)) {
                    charge = charge - 1;
                    pulse = 24;
                    i = 0;
                    while (i < 64) { bv[i] = 0; i = i + 1; }
                    cabsound(4);
                }

                /* spawn and move the ships */
                if (spawn > 0) spawn = spawn - 1;
                if ((spawn == 0) & (remain > 0)) {
                    i = 0;
                    slot = -1;
                    while (i < 32) {
                        if ((eh[i] == 0) & (slot < 0)) slot = i;
                        i = i + 1;
                    }
                    if (slot >= 0) {
                        i = slot;
                        k = total - remain;
                        rng = roll(rng);
                        ek[i] = stage;
                        ea[i] = 0;
                        eh[i] = 1;
                        if ((stage == 5) | (stage == 7)) eh[i] = 2;
                        ex[i] = 72 + ((k % 9) * 106);
                        if (stage == 2) ex[i] = 96 + (rng % 832);
                        if (stage == 3) ex[i] = 160 + ((k % 7) * 116);
                        if (stage == 5) ex[i] = 128 + ((k % 8) * 108);
                        if (stage == 6) ex[i] = 128 + ((k % 2) * 768);
                        if (stage == 7) ex[i] = 96 + (rng % 832);
                        ey[i] = 120;
                        ev[i] = 2 + (stage % 3);
                        if (stage == 6) ev[i] = 4;
                        remain = remain - 1;
                        spawn = clamp(39 - (wave * 2), 12, 37);
                        if (mode == 2) spawn = spawn + 10;
                    }
                }
                alive = 0;
                i = 0;
                while (i < 32) {
                    if (eh[i] > 0) {
                        alive = alive + 1;
                        ea[i] = ea[i] + 1;
                        ey[i] = ey[i] + ev[i];
                        k = ek[i];
                        if (k == 2) ex[i] = ex[i] + tri(ea[i] * 2) / 4;
                        if (k == 3) ex[i] = ex[i] + tri(ea[i]) / 3;
                        if (k == 5) ex[i] = ex[i] + tri(ea[i] + (i * 7)) / 5;
                        if (k == 6) {
                            if (ex[i] < 512) ex[i] = ex[i] + 3;
                            else ex[i] = ex[i] - 3;
                        }
                        if (k == 7) ex[i] = ex[i] + tri(ea[i] * 3) / 3;
                        ex[i] = clamp(ex[i], 44, 980);
                        if (ey[i] > 1060) {
                            eh[i] = 0;
                            escaped = escaped + 1;
                            if ((escaped % 5) == 0) breach = 1;
                            chain = 0;
                            combo = 1;
                        }
                    }
                    i = i + 1;
                }
                if (boss > 0) {
                    bossx = 512 + (tri(age / 2) * 22);
                    bossy = 224 + (tri(age / 3) * 3);
                    if (stage == 8) {
                        bossx = 512 + (tri(age) * 23);
                        bossy = 260 + (tri(age / 2) * 5);
                    }
                }

                /* enemy shots */
                firetime = firetime - 1;
                if (firetime <= 0) {
                    firetime = clamp(54 - (wave * 2), 15, 52);
                    if (mode == 1) firetime = clamp(firetime - 12, 9, 54);
                    if (mode == 2) firetime = firetime + 20;
                    x = -1;
                    y = 0;
                    if (boss > 0) {
                        x = bossx;
                        y = bossy + 32;
                        firetime = clamp(firetime / 2, 12, 28);
                    } else {
                        rng = roll(rng);
                        j = rng % 32;
                        k = 0;
                        while ((k < 32) & (x < 0)) {
                            i = (j + k) % 32;
                            if ((eh[i] > 0) & (ey[i] < 720)) {
                                x = ex[i];
                                y = ey[i] + 20;
                            }
                            k = k + 1;
                        }
                    }
                    if (x >= 0) {
                        n = 1;
                        if (boss > 0) n = 3;
                        if ((boss > 0) & (stage == 8)) n = 5;
                        j = 0;
                        i = 0;
                        while ((i < 64) & (j < n)) {
                            if (bv[i] == 0) {
                                bx[i] = x;
                                by[i] = y;
                                bv[i] = 8 + clamp(wave / 3, 0, 5);
                                bw[i] = clamp((px - x) / 48, -5, 5);
                                if (n > 1) bw[i] = bw[i] + ((j - (n / 2)) * 4);
                                j = j + 1;
                            }
                            i = i + 1;
                        }
                    }
                }

                /* hits and drops */
                i = 0;
                while (i < 24) {
                    if (sv[i]) {
                        sy[i] = sy[i] - sv[i];
                        if (sy[i] < 100) sv[i] = 0;
                        hit = -1;
                        j = 0;
                        while (j < 32) {
                            if ((sv[i] > 0) & (eh[j] > 0)) {
                                if (near(sx[i], sy[i], ex[j], ey[j], 25, 24)) {
                                    sv[i] = 0;
                                    eh[j] = eh[j] - 1;
                                    if (eh[j] == 0) hit = j;
                                    else cabsound(1);
                                }
                            }
                            j = j + 1;
                        }
                        if (hit >= 0) {
                            x = ex[hit]; y = ey[hit];
                            kills = kills + 1;
                            color = 3 + (ek[hit] % 4);
                            score = score + ((80 + (ek[hit] * 20)) * combo);
                            combo = clamp(combo + 1, 1, 5);
                            chain = 100;
                            cabsound(2);
                            rng = roll(rng);
                            if ((loot == 0) & ((rng % 6) == 0)) {
                                loot = 1 + ((rng / 6) % 3);
                                lootx = x; looty = y; loottime = 600;
                            }
                            k = 0; j = 0;
                            while ((j < 96) & (k < 12)) {
                                if (ft[j] == 0) {
                                    rng = roll(rng);
                                    fx[j] = x; fy[j] = y;
                                    fdx[j] = (rng % 25) - 12;
                                    rng = roll(rng);
                                    fdy[j] = (rng % 25) - 12;
                                    ft[j] = 12 + (rng % 14); fc[j] = color;
                                    k = k + 1;
                                }
                                j = j + 1;
                            }
                        }
                        if ((sv[i] > 0) & (boss > 0)) {
                            if (near(sx[i], sy[i], bossx, bossy, 84, 42)) {
                                boss = boss - 1;
                                sv[i] = 0;
                                flash = 4;
                                cabsound(1);
                                if (boss == 0) {
                                    score = score + (1500 * combo);
                                    cabsound(5);
                                    k = 0;
                                    while (k < 96) {
                                        rng = roll(rng);
                                        fx[k] = bossx + (rng % 120) - 60;
                                        fy[k] = bossy;
                                        fdx[k] = (rng % 33) - 16;
                                        rng = roll(rng);
                                        fdy[k] = (rng % 33) - 16;
                                        ft[k] = 20 + (rng % 25); fc[k] = 4 + (k % 3);
                                        k = k + 1;
                                    }
                                }
                            }
                        }
                    }
                    i = i + 1;
                }

                if (pulse > 20) {
                    i = 0;
                    while (i < 64) { bv[i] = 0; i = i + 1; }
                }
                hit = breach;
                breach = 0;
                i = 0;
                while (i < 64) {
                    if (bv[i]) {
                        bx[i] = bx[i] + bw[i];
                        by[i] = by[i] + bv[i];
                        if ((by[i] > 1060) | (bx[i] < 0) | (bx[i] > 1024)) bv[i] = 0;
                        if ((bv[i] > 0) & (inv == 0)) {
                            if (near(px, py, bx[i], by[i], 23, 23)) {
                                bv[i] = 0; hit = 1;
                            }
                        }
                    }
                    i = i + 1;
                }
                i = 0;
                while (i < 32) {
                    if ((eh[i] > 0) & (inv == 0)) {
                        if (near(px, py, ex[i], ey[i], 40, 36)) {
                            eh[i] = 0; hit = 1;
                        }
                    }
                    i = i + 1;
                }
                if (hit) {
                    if (shield) {
                        shield = 0;
                        inv = 70;
                        cabsound(4);
                    } else {
                        lives = lives - 1;
                        inv = 150;
                        chain = 0; combo = 1;
                        rapid = 0;
                        flash = 12;
                        cabsound(3);
                        if (lives == 0) {
                            if (score > record) cabsave(mode, score);
                            state = 5;
                        }
                    }
                }
                if (loot) {
                    looty = looty + 4;
                    loottime = loottime - 1;
                    if (near(px, py, lootx, looty, 35, 35)) {
                        if (loot == 1) rapid = 600;
                        if (loot == 2) shield = 1;
                        if (loot == 3) charge = clamp(charge + 1, 0, 3);
                        loot = 0;
                        score = score + 150;
                        cabsound(5);
                    }
                    if ((looty > 1040) | (loottime == 0)) loot = 0;
                }
                if ((state == 2) & (score >= nextlife)) {
                    lives = clamp(lives + 1, 0, 6);
                    nextlife = nextlife + 10000;
                    cabsound(5);
                }
                if (((remain == 0) & (alive == 0)) & (boss == 0)) {
                    if (state == 2) {
                        bonus = (lives * 100) + (charge * 50) + (kills * 25);
                        if (escaped == 0) bonus = bonus + 300;
                        score = score + bonus;
                        state = 3;
                        delay = 125;
                        cabsound(5);
                    }
                }
            }
            if (state == 3) {
                delay = delay - 1;
                if (delay <= 0) {
                    wave = wave + 1;
                    charge = clamp(charge + 1, 0, 3);
                    state = 1;
                    banner = 100;
                }
            }
            if (state != 4) {
                i = 0;
                while (i < 24) {
                    starsy[i] = (starsy[i] + starv[i]) % 240;
                    i = i + 1;
                }
                i = 0;
                while (i < 96) {
                    if (ft[i] > 0) {
                        fx[i] = fx[i] + fdx[i]; fy[i] = fy[i] + fdy[i];
                        ft[i] = ft[i] - 1;
                    }
                    i = i + 1;
                }
            }
            if ((state != 0) & (score > best)) best = score;

            if (state == 0) {
                score = 0; lives = 0; charge = 0; wave = 0; combo = 1;
                rapid = 0; shield = 0; best = cabload(mode);
            }

            /* draw */
            cabclear(0);
            i = 0;
            while (i < 24) {
                color = 1;
                if (starv[i] == 3) color = 2;
                cabrect(starsx[i], 28 + starsy[i], 1, 1, color);
                i = i + 1;
            }
            cabrect(0, 0, 256, 25, 0);
            cabtext(8, 4, "1UP", 6, 1);
            cabnum(8, 14, score, 7, 7);
            cabtext(104, 4, "HIGH SCORE", 6, 1);
            cabnum(113, 14, best, 7, 7);
            if (state != 0) {
                cabtext(214, 4, "ROUND", 6, 1);
                cabnum(226, 14, wave, 2, 7);
                cabrect(0, 269, 256, 19, 0);
                cabrect(0, 269, 256, 1, 3);
                i = 0;
                while (i < lives) { cabsprite(0, 12 + (i * 13), 279, 3, 0); i = i + 1; }
                cabtext(102, 276, "BOMB", 7, 1);
                i = 0;
                while (i < charge) { cabrect(132 + (i * 7), 276, 4, 6, 4); i = i + 1; }
                cabtext(172, 276, "X", 7, 1);
                cabnum(184, 276, combo, 1, 4);
                if (rapid) cabtext(214, 276, "R", 5, 1);
                if (shield) cabtext(232, 276, "S", 3, 1);
            }

            if (state != 0) {
                if (boss == 0) {
                    cabtext(8, 30, "MISS", 2, 1);
                    cabnum(38, 30, escaped % 5, 1, 6);
                    cabtext(46, 30, "/5", 8, 1);
                }
                i = 0;
                while (i < 32) {
                    if (eh[i] > 0) {
                        color = 3 + (ek[i] % 4);
                        if (eh[i] > 1) color = 7;
                        cabsprite(1 + (ek[i] % 6), ex[i] / 4, ey[i] / 4, color, (age / 12) % 2);
                    }
                    i = i + 1;
                }
                if (boss > 0) {
                    color = 6;
                    if (stage == 8) color = 5;
                    if (flash) color = 7;
                    cabsprite(7, bossx / 4, bossy / 4, color, (age / 9) % 2);
                    cabrect(64, 30, 128, 3, 8);
                    cabrect(64, 30, (boss * 128) / bossmax, 3, color);
                }
                i = 0;
                while (i < 24) {
                    if (sv[i]) cabrect(sx[i] / 4, sy[i] / 4, 1, 5, 4);
                    i = i + 1;
                }
                i = 0;
                while (i < 64) {
                    if (bv[i]) cabrect(bx[i] / 4, by[i] / 4, 2, 4, 6);
                    i = i + 1;
                }
                i = 0;
                while (i < 96) {
                    if (ft[i] > 0) cabrect(fx[i] / 4, fy[i] / 4, 1 + (ft[i] / 20), 1, fc[i]);
                    i = i + 1;
                }
                if (loot) {
                    cabsprite(8, lootx / 4, looty / 4, 4, loot - 1);
                }
                if ((lives > 0) & ((inv == 0) | (((tick / 5) % 2) == 0))) {
                    cabsprite(0, px / 4, py / 4, 3, (tick / 4) % 2);
                    if (shield) cabbox((px / 4) - 9, (py / 4) - 8, 19, 17, 3);
                }
                if (pulse) {
                    n = (25 - pulse) * 6;
                    cabbox((px / 4) - n, (py / 4) - n, (n * 2) + 1, (n * 2) + 1, 4);
                }
            }
            if (state == 0) {
                cabrect(0, 44, 256, 212, 0);
                cabtext(81, 56, "RAID", 7, 4);
                cabtext(77, 102, "SHOOT THE RAIDERS", 3, 1);
                cabsprite(1, 76, 125, 4, (tick / 12) % 2);
                cabsprite(3, 110, 125, 5, (tick / 12) % 2);
                cabsprite(5, 144, 125, 6, (tick / 12) % 2);
                cabsprite(6, 178, 125, 3, (tick / 12) % 2);
                cabtext(101, 151, "GAME TYPE", 7, 1);
                if (mode == 0) cabtext(99, 165, "< NORMAL >", 4, 1);
                if (mode == 1) cabtext(105, 165, "< HARD >", 4, 1);
                if (mode == 2) cabtext(93, 165, "< PRACTICE >", 4, 1);
                if ((tick / 30) % 2) cabtext(86, 195, "PRESS RETURN", 7, 1);
                cabtext(56, 230, "ARROWS MOVE / SPACE FIRE", 7, 1);
                cabtext(86, 242, "X BOMB / P STOP", 7, 1);
                cabtext(80, 272, "1 PLAYER GAME", 2, 1);
            }
            if ((state == 1) | (state == 3) | (state == 4) | (state == 5)) {
                cabrect(44, 113, 168, 54, 0);
                if (state == 1) {
                    cabtext(100, 125, "ROUND", 7, 1);
                    cabnum(136, 125, wave, 2, 7);
                    cabtext(99, 145, "READY", 4, 2);
                }
                if (state == 3) {
                    cabtext(83, 123, "ROUND CLEAR", 7, 1);
                    cabtext(92, 144, "BONUS", 4, 1);
                    cabnum(128, 144, bonus, 5, 7);
                }
                if (state == 4) {
                    cabtext(92, 122, "PAUSED", 7, 2);
                    cabtext(59, 148, "P TO PLAY / ESC TO END", 7, 1);
                }
                if (state == 5) {
                    cabtext(74, 117, "GAME OVER", 6, 2);
                    if (score > record) cabtext(104, 140, "HI SCORE", 4, 1);
                    cabtext(83, 154, "PRESS RETURN", 7, 1);
                }
            }
            cabpresent();
        }
    }
    if ((state != 0) & (score > record)) cabsave(mode, score);
    cabclose();
    return(0);
}
