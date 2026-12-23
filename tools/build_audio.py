"""Deterministic original synthesized foley; encode offline to immutable Vorbis."""
import math
import random
import struct
import subprocess
import tempfile
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "assets/audio"
OUT.mkdir(parents=True, exist_ok=True)

def render(name, seconds, voice, seed):
    rng = random.Random(seed)
    low = 0.
    frames = bytearray()
    for i in range(round(seconds * RATE)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .07 * (noise - low)
        value = voice(t, noise, low)
        fade = min(1., t/.012, (seconds-t)/.035)
        frames += struct.pack("<h", round(max(-.95,min(.95,value*fade))*32767))
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp)/"source.wav"
        with wave.open(str(path), "wb") as w:
            w.setparams((1,2,RATE,0,"NONE","not compressed"))
            w.writeframes(frames)
        subprocess.run(["ffmpeg","-loglevel","error","-y","-i",str(path),"-c:a","libvorbis","-q:a","4",str(OUT/(name+".ogg"))],check=True)

def tone(t, hz):
    return math.sin(math.tau*t*hz)

for surface in ("wood","carpet"):
    for i in range(4):
        def step(t, noise, low):
            heel = math.exp(-t*25)
            toe = math.exp(-abs(t-.115)*40)
            if surface == "wood":
                return .31*heel*tone(t,85+i*9)+.21*(heel+toe)*low+.055*(heel+toe)*noise+.09*toe*tone(t,150+i*7)
            return .20*heel*tone(t,62+i*5)+.42*(heel+toe)*low+.025*toe*noise
        render(f"step_{surface}_{i}",.32,step,19+i)
render("hotel_air",16,lambda t,n,l:.16*l+.035*tone(t,50)+.019*tone(t,101)+.025*tone(t,73)*(.5+.5*tone(t,.25)),91)
render("tension",2.8,lambda t,n,l:(.13*tone(t,43)+.06*tone(t,47)+.2*l)*math.sin(math.pi*t/2.8)**2,12)
render("cue",.55,lambda t,n,l:(.24*tone(t,520)+.12*tone(t,780)+.04*n)*math.exp(-t*7),7)
render("freeze",1.1,lambda t,n,l:(.18*math.sin(math.tau*(190*t-55*t*t))+.12*l)*math.exp(-t*2.8),8)
print("Generated 12 original Ogg Vorbis clips.")
