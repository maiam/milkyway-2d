"""Draw the game's original sprites at native pixel resolution."""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

OUT = Path(__file__).parent
INK = '#251e29'

def sprite(name, size, paint):
    image = Image.new('RGBA', size)
    paint(ImageDraw.Draw(image))
    image.save(OUT / f'{name}.png')

def tree(d, variant):
    d.ellipse((20,109,115,124), fill=(26,28,44,89))
    d.polygon([(53,114),(58,77),(72,72),(77,112),(88,119),(54,119)], fill='#694638', outline=INK)
    d.line((63,108,65,86), fill='#ad7250', width=4)
    palette = [('#395e48','#518357','#7aab63','#a8c976'),('#345d51','#478474','#65a37f','#9cc48b'),('#6b6144','#879350','#aab562','#cdd67f')][variant]
    for x,y,r in [(65,63,48),(43,65,26),(87,57,31),(61,38,35),(40,42,20),(75,25,24)]:
        d.ellipse((x-r,y-r//2,x+r,y+r//2), fill=palette[0], outline='#263c32')
        d.ellipse((x-r+3,y-r//2+1,x+r-4,y+r//2-5), fill=palette[1])
        d.ellipse((x-r+6,y-r//2+2,x+r-8,y+2), fill=palette[2])
        d.line((x-r//2,y-r//3,x+r//5,y-r//3), fill=palette[3], width=2)

def building(d, kind, damaged=False):
    if kind == 'tower':
        d.ellipse((12,103,119,122),fill=(26,28,44,89))
        d.polygon([(31,47),(94,47),(87,109),(67,118),(34,109)],fill='#a69a85',outline=INK)
        d.polygon([(70,53),(94,47),(87,109),(67,118)],fill='#6f6870',outline='#5b535b')
        d.polygon([(20,48),(31,29),(42,29),(42,37),(53,37),(53,26),(67,26),(67,37),(79,37),(79,29),(92,29),(104,47),(89,62),(34,62)],fill='#ccc0a6',outline=INK)
        d.rectangle((49,74,58,87),fill='#443741')
        d.rectangle((51,75,54,82),fill='#eac177')
        d.line((65,8,65,31),fill=INK,width=2)
        d.polygon([(66,8),(95,10),(88,17),(94,23),(66,20)],fill='#e7ad59',outline='#704739')
        return
    red = kind == 'enemy'
    roof = ('#7e3b47','#ae544f','#d77b62','#eca581') if red else ('#274d59','#377181','#559cac','#87bfc0')
    d.ellipse((12,157,181,186), fill=(26,28,44,89))
    d.polygon([(30,99),(146,99),(163,124),(156,165),(130,182),(34,171)],fill='#b9a987',outline=INK)
    d.polygon([(130,118),(165,103),(156,165),(130,182)],fill='#827766',outline='#5e5353')
    d.polygon([(18,108),(42,76),(49,62),(96,35),(135,52),(173,101),(158,120),(115,124),(83,103),(36,119)],fill=roof[0],outline=INK)
    d.polygon([(20,105),(48,75),(96,36),(98,57),(81,93),(35,113)],fill=roof[2],outline=roof[0])
    d.polygon([(96,36),(135,52),(170,100),(154,112),(113,115),(81,93),(98,57)],fill=roof[1],outline=roof[0])
    d.line([(48,75),(96,36),(134,52)],fill=roof[3],width=3)
    for pts in [[(41,89),(87,65)],[(32,99),(84,80)],[(96,65),(143,68)],[(91,77),(151,81)],[(86,89),(162,93)],[(103,102),(157,105)]]:
        d.line(pts,fill=roof[0],width=2)
    for x,y in [(38,127),(99,133)]:
        d.rounded_rectangle((x,y,x+20,y+21),radius=6,fill='#524044',outline=INK)
        d.rectangle((x+4,y+6,x+15,y+16),fill='#eab365')
        d.line((x+10,y+4,x+10,y+19),fill='#855346',width=2)
    d.rounded_rectangle((64,132,91,178),radius=11,fill='#64483c',outline=INK)
    d.rectangle((70,143,85,175),fill='#8a5e45')
    d.line((77,140,77,175),fill='#5e4035',width=2)
    d.rectangle((82,156,85,158),fill='#e5be77')
    for x,y in [(38,155),(48,161),(104,161),(112,152),(138,146),(145,137),(139,161)]:
        d.rectangle((x,y,x+10,y+3),fill='#d3c1a1' if x<130 else '#a09480')
    d.line((99,15,99,42),fill=INK,width=2)
    d.polygon([(100,15),(131,18),(123,24),(129,31),(100,28)],fill='#df8068' if red else '#eac16c',outline=roof[0])
    if damaged:
        d.polygon([(103,73),(117,70),(125,77),(118,84),(112,83),(108,89),(102,82)], fill=INK)
        d.line([(100,69),(108,78),(112,78)], fill='#7c5c46', width=2)
        d.line([(43,149),(55,150),(50,155),(53,164)], fill='#6a5652', width=2)
        d.line([(147,131),(141,137),(146,142),(138,149)], fill='#534953', width=2)


def person(d, kind, step):
    ox,oy = (64,112) if kind != 'worker' else (0,0)
    def box(x,y,a,b): return (x+ox,y+oy,a+ox,b+oy)
    def roundbox(x,y,a,b,r,color,edge=INK): d.rounded_rectangle(box(x,y,a,b),r,fill=color,outline=edge)
    d.ellipse(box(15,47,50,57), fill=(26,28,44,89))
    red = kind == 'raider'
    cloth = '#c15e55' if red else '#579899'
    roundbox(22,34,45,51,6,cloth)
    roundbox(21,46-step,30,54-step,3,'#584250')
    roundbox(36,46+step,45,54+step,3,'#584250')
    roundbox(19,16,47,39,9,'#d99568')
    roundbox(21,18,43,35,8,'#efba88',None)
    if kind == 'worker':
        roundbox(18,13,46,25,6,'#a37548')
        roundbox(14,21,50,27,3,'#e0ae66')
    else:
        roundbox(18,12,48,27,7,'#aa7773' if red else '#96b2ba')
        d.rectangle(box(26,13,29,22),fill='#eed3a1')
        roundbox(44,29,48,50,1,'#76503d')
        roundbox(44,18,49,40,2,'#dfe4d2')
        roundbox(40,38,52,41,1,'#b18b59')
    d.rectangle(box(29,28,30,31),fill=INK)
    d.rectangle(box(39,28,40,31),fill=INK)
    roundbox(16,35+step,24,42+step,4,'#e3a578')
    roundbox(43,36-step,50,43-step,4,'#e3a578')

def rock(d):
    d.ellipse((5,47,61,58),fill=(26,28,44,89))
    for x,y in [(9,25),(25,15),(35,29)]:
        d.polygon([(x,y+22),(x+3,y+8),(x+14,y),(x+23,y+5),(x+26,y+19),(x+19,y+25)],fill='#8c8585',outline=INK)
        d.polygon([(x+3,y+8),(x+14,y),(x+23,y+5),(x+17,y+14),(x+8,y+16)],fill='#bbb1a0')
        d.polygon([(x+6,y+12),(x+11,y+8),(x+17,y+11),(x+12,y+17),(x+7,y+16)],fill='#e6b85e',outline='#a77a4d')

def grass(d, seed):
    rng = Random(seed)
    d.rectangle((0,0,63,63),fill=['#8bac69','#8ead6b','#8bab68','#90ae6c'][seed])
    for _ in range(10):
        x,y = rng.randrange(2,61),rng.randrange(3,61)
        c = rng.choice(['#779954','#a3bc77','#96b471'])
        d.line([(x-2,y-1),(x,y+1),(x+2,y-2)],fill=c)
    if seed == 2:
        d.rectangle((43,41,44,42),fill='#efcd85')
        d.rectangle((47,45,48,46),fill='#f0db9a')

for i in range(3):
    sprite(f'tree-{i}',(128,128),lambda d: tree(d,i))
for kind in ('keep','enemy','tower'):
    sprite(kind,(128,128) if kind=='tower' else (192,192),lambda d: building(d,kind))
for kind in ('keep','enemy'):
    sprite(f'{kind}-damaged',(192,192),lambda d: building(d,kind,damaged=True))
for kind in ('worker','guard','raider'):
    for i,step in enumerate((0,2,-2)):
        sprite(f'{kind}-{i}',(64,64) if kind=='worker' else (192,192),lambda d: person(d,kind,step))
sprite('gold',(64,64),rock)
for i in range(4):
    sprite(f'grass-{i}',(64,64),lambda d: grass(d,i))
