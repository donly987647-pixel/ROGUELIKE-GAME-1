"""마을 사람들과 펫: 참고한 작은 도트 비율 그대로. 사람은 npc_<자리>_0~2 (서기, 숨, 눈 감기), 펫은 p_<이름>_0~1"""
from tiny import T, np
from horde import pal, tool, size
from polish import light
NPC = {}; PET = {}
def npc(name, p, rows, feet, front=None, arm=None): NPC[name] = (pal(p), rows, feet, front, arm)
def pet(name, p, rows, feet=None, wing=None): PET[name] = (pal(p), rows, feet, wing)
npc('smith', 'B=8a5638 b=54322c S=c88c58 E=241030 K=241428 G=d8a040 C=9ce0e8 A=a8683c a=6a3c2c R=5c6a86 W=fff0dc', """
.BB........BB.
BBBB......BBBB
BSBBBBBBBBBBSB
.BBBBBBBBBBBB.
.BGGGGBBGGGGB.
.BGCCGGGGCCGB.
.BGGGGBBGGGGB.
.BBBEBBBBEBBb.
.BBBESSSSEBBb.
.BBBSSKKSSBBb.
..BBSSSSSSBb..
.RRAAAAAAAARR.
RRRAAAAAAAARRR
RRRAAAAAAAaRRR
BB.AAaaaaAa.BB
BB.AAAAAAAa.BB
...AAAAAAAa...
""", ('4a3428', 3, 2, 4), arm=(7, -6, 'hammer', -1.35, ('a8b0c4', '7a4c30', 'd8e0ec'), 13))
npc('sell', 'W=ffe8f0 w=c8a0c0 S=5a4250 E=ffe8b0 H=e0b870 h=a87c4c R=d04c60 r=8c2c50 C=fff0dc K=241428', """
....WWWWWW....
..WWWWWWWWWW..
.WWWWWWWWWWWW.
HHWWWWWWWWWWHH
HhHSSSSSSSSHhH
H.HSSSSSSSSH.H
HHSSESSSSESSHH
..SSESSSSESS..
..SSSSSSSSSS..
...SSSSSSSS...
..WWWWWWWWWW..
.RRRCCCCCCRRR.
.RRRCCCCCCRRr.
SSRRCCCCCCRrSS
.RRRCCCCCCRRr.
.RRRCRRRRCRRr.
.RRRRRRRRRRRr.
""", ('4a3040', 3, 1, 3))
npc('codex', 'B=7a6250 b=4c3c3c F=ecd8b4 E=241030 G=e8b850 Y=f0a040 N=3c4a7c n=242a54 R=b03c4c W=fff0dc', """
.B..........B.
.BB........BB.
.BBBBBBBBBBBB.
.BBBBBBBBBBBB.
.BGGGGBBGGGGB.
.GFFFFGGFFFFG.
.GFEEFGGFEEFG.
.GFEEFYYFEEFG.
.BGGGGYYGGGGB.
.BBBBBBBBBBBb.
.NNNNNNNNNNNN.
NNNWNNNNNNWNNN
NNRRRRRRRRRRNN
BBRRRGGGGRRRBB
.NRRRRRRRRRRN.
.NNNNNNNNNNNn.
.NGGGGGGGGGGn.
""", ('d8904c', 3, 1, 3))
npc('dojo', 'W=f8f4f0 w=b0a4c8 P=ffa8b8 E=241030 R=e04458 K=241428 C=fff0dc c=c0a8b0 B=3c3050', """
..WW....WW....
.WPW....WPW...
.WPW....WPW...
.WPW....WPW...
.WWWWWWWWWW...
RRRRRRRRRRRRR.
.WWWWWWWWWWwRR
.WWEWWWWEWWw.R
.WWEWWWWEWWw..
.WWWWPPWWWWw..
..WWWWWWWWw...
..CCCKKCCCC...
.CCCCCKCCCCC..
WWCCCCCKCCCWW.
..BBBBBBBBB...
..CCCCCBCCc...
..CCCCCBCCc...
""", ('b0a4c8', 3, 2, 3))
npc('gacha', 'G=8c94a8 g=545c7c K=241c38 E=ffe27a W=f0f0f8 P=5c3c90 p=38245c Y=ffd24a R=e04458 B=a8b0c4', """
...PPPPPPPP...
...PPPPPPPp...
...PPPPPPPp...
...YYYYYYYY...
.PPPPPPPPPPPP.
..G........G..
..GGGGGGGGGG..
.GGKKGGGGKKGg.
.GKKEKGGKEKKg.
.GKKEKGGKEKKg.
.GGKWWKKWWKGg.
..gWWWWWWWWg..
..PPPRRRRPPP..
.PPPPWRRWPPPP.
GGPPPWWWWPPpGG
..PPPWWWWPPp..
..PPPPPPPPPp..
""", ('38245c', 3, 2, 4))
npc('pet', 'Y=f0c868 y=b0803c W=fff6e8 w=c8b0b0 E=241030 P=ff9cac B=4c78b0 b=2c4880 R=d04c50 S=ffe8d8', """
.....YYYYYY...
....YYYYYYYY..
....RRRRRRRR..
YYYYYYYYYYYYYY
.yWWWWWWWWWWy.
WWWWWWWWWWWWWW
WPWWEWWWWEWWPW
WWWWEWWWWEWWWW
.WWWWPPPPWWWw.
.WWWWPWWPWWWw.
..WWWWWWWWWw..
..WBWWWWWWBW..
.WWBBBBBBBBWW.
WW.BBBBBBBb.WW
...BBYBBYBb...
...BBBBBBBb...
""", ('5a3c34', 3, 2, 4))
npc('wear', 'L=e8a040 l=a85c2c M=b0502c m=743030 E=241030 K=241428 Y=ffd24a R=c83c4c r=801c44 W=fff0dc', """
.....Y.Y.Y....
.....YYYYY....
..MMMMMMMMMM..
.MMMMMMMMMMMM.
MMMLLLLLLLLMMM
MMLLLLLLLLLLMM
MMLLELLLLELLMM
MMLLELLLLELLMM
MMLLLLKKLLLLMM
.MMLLWWWWLLMM.
.MMMMWWWWMMMM.
..MMMMMMMMMM..
.RRRRRRRRRRRR.
LLRRRWWWWRRRLL
..RRRWYYWRRr..
..RRRWWWWRRr..
..RRRRRRRRRr..
""", ('743030', 3, 2, 4))
# ---- 펫
pet('duck', 'Y=ffd24a y=c8903c C=a8502c E=241030 O=f08a30', """
...CCCC...
..CCCCCC..
..YYYYYY..
..YYEYYE..
..YYEYYEOO
..YYYYYYOO
YY.YYYYY..
YYYYYYYYy.
.YYYYYYYy.
..YYYYYy..
""", ('f08a30', 2, 1, 2))
pet('mouse', 'G=c8c0d0 g=847c9c P=ff9cb4 E=241030 Y=ffd24a', """
.GG....GG..
GPPG..GPPG.
GPPGGGGPPG.
.GGGGGGGG..
.GGEGGGEGP.
.GGEGGGEG..
.GGGGGGGg..
.GYYYYYGg..
.GYYYYYgg..
""", ('ff9cb4', 2, 1, 2))
pet('frog', 'G=7cd058 g=3c8c4c E=241030 W=ffffff C=e8f8b0 P=ff9cac', """
.GGG..GGG..
GGWEGGGWEG.
GGWEGGGWEG.
GGGGGGGGGGG
GGGGGGGGGGg
GgggggggggG
GGCCCCCCGGg
GGCCCCCCGGg
.GGGGGGGGg.
""", ('3c8c4c', 3, 1, 4))
pet('snail', 'S=f8d8a0 s=c89c68 P=f090a8 C=fff0dc E=241030', """
.........S.S
..PPPPP..S.S
.PCCCCCP.SSS
PCPPPPPCPSES
PCPCCCPCPSES
PCPPPPPCPSSS
.PCCCCCPSSS.
SSPPPPPSSSs.
SSSSSSSSSs..
""")
pet('bunny', 'W=fff8f4 w=b8a4c8 P=ffa4b8 E=241030 G=7cb85c', """
.WW..WW...
.WP..WP...
.WP..WP...
.WWWWWWW..
WWWWWWWWW.
WWEWWWEWw.
WWEWWWEWw.
WPWWWWWPw.
.WWWWWWw..
WWWWWWWWw.
WWWWWWWw..
""", ('ffa4b8', 2, 1, 2))
pet('crab', 'R=e0783c r=9c4030 E=241030 W=fff0dc', """
RR.......RR
R.R.R.R.R.R
RRR.E.E.RRR
.R.RRRRR.R.
.RRRRRRRRR.
RRWRRWRRWRr
RRRRRRRRRRr
.rRRRRRRRr.
.R.R...R.R.
""")
pet('hamster', 'B=e8a860 b=a8683c W=fff4e4 E=241030 P=ffa4b0', """
.BB....BB.
.BBBBBBBB.
BBBWWBBBBB
BWWEWWWEWB
BWWEWWWEWB
WWPWWWWPWW
WWWWWWWWWw
BWWWWWWWBb
.BBBBBBBb.
""", ('ffa4b0', 2, 1, 2))
pet('chick', 'Y=ffe06a y=d89c3c E=241030 O=f08a30 C=b8642c', """
....C.....
...CCC....
..YYYYYY..
.YYYYYYYY.
.YYEYYEYY.
.YYEYYEOOO
.YYYYYYYY.
YYYYYYYYyY
.YYYYYYyy.
..YYYYyy..
""", ('f08a30', 2, 1, 2))
pet('cat', 'W=c8b8f8 w=8068c0 P=ff9cc8 E=241030 Y=ffe27a', """
.W.....W....
.WW...WW....
.WWWYWWW....
.WWWWWWWW.W.
.WWEWWEWW.WW
.WWEWWEWW..W
.WWWPPWWw.WW
..WWWWWWWWW.
..WWWWWWWWw.
..WWWWWWWw..
""", ('8068c0', 2, 1, 2))
pet('turtle', 'G=a8d870 g=5c9c50 S=7cc060 E=241030 B=e8c878', """
..GGGGG.....
.GGgGGgGG...
GGGGgGGGGGSS
GgGGGGGgGSES
GGGgGGGGGSES
GGGGGGGGgSSS
BBBBBBBBBBS.
.SS.....SS..
""")
pet('hedgehog', 'B=7c4c38 b=4a2c30 S=f0c898 E=241030 K=241030', """
..B.B.B.....
.BBBBBBBB...
BBBbBBbBBSS.
BBBBBBBBSSS.
BbBBbBBBSESS
BBBBBBBBSESK
BBbBBbBBSSS.
BBBBBBBSSS..
.bbbbbSSSs..
""", ('a86c50', 3, 1, 2))
pet('corgi', 'O=e89848 o=a85c30 W=fff4e4 E=241030 K=241030 P=ffa4b0', """
.O....O.....
.OO..OO.....
.OOOOOO.....
.OOWWOO...O.
.OEWWEO..OO.
.OEWWEOOOOO.
.WWKKWWOOOo.
..WPPWWOOOo.
...WWWWOOo..
...WWWOOOo..
""", ('fff4e4', 3, 1, 2))
pet('jellyfish', 'B=8cdcf8 b=4c90d0 W=f0fcff E=18305c', """
..BBBBBB..
.BWBBBBBB.
BWBBBBBBBB
BBBEBBEBBb
BBBEBBEBBb
BBBBBBBBBb
.bBbBBbBb.
.B.B..B.B.
.B..B.B..B
..B.B..B..
""")
pet('fox', 'B=a8e0f8 b=5c9cd0 W=f4fcff E=18305c K=18305c R=e85870', """
.B....B.....
.BB..BB.....
.BBBBBB..BB.
.BBBBBB.BBBB
.BEBBEB.BBBW
.BEBBEB.BBWW
.WWKKWWBBWW.
..RRRRBBBb..
..WWBBBBBb..
..WWBBBBb...
""", ('5c9cd0', 3, 1, 2))
pet('drake', 'B=8a4c38 b=54282c Y=ffb43c E=ffe27a C=f8d090', """
.Y...Y......
.YB.BY......
.BBBBBB.....
.BEBBEB..YY.
.BEBBEB.YYY.
.BBBBBBBYY..
..CCCBBBBb..
.BCCCBBBBBb.
.BCCCBBBb.BY
..BBBBBb....
""", ('54282c', 3, 1, 2))
pet('lamb', 'W=fff4fc w=c0a8d8 S=ffd8c0 E=241030 P=ffa4b8', """
..WWWWW.....
.WWWWWWWWW..
SWSSSSWWWWW.
SSSSSSSWWWWW
.SESSESWWWWw
.SESSESWWWWw
.SSPPSSWWWw.
..SSSSWWWWw.
...WWWWWWw..
""", ('a88c98', 3, 1, 2))
pet('penguin', 'B=4c6cb0 b=2c3c78 W=ffffff E=241030 O=ffa030 R=e85060', """
..BBBBBB..
.BBBBBBBB.
.BWWBBWWB.
.BWEWWEWB.
.BWEWWEWB.
.BWWOOWWB.
.RRRRRRRR.
BBWWWWWWBB
BBWWWWWWbB
.BWWWWWWb.
""", ('ffa030', 2, 1, 3))
pet('bee', 'Y=ffd24a K=3a2434 E=241030 P=ff9cac', """
..K....K..
..YYYYYY..
.YYYYYYYY.
.YEYYYEYY.
.YEYYYEYYK
.YPYYYPYY.
.KKKKKKKK.
.YYYYYYYY.
..KKKKKK..
""", None, ('A=e8f6ff a=98c0e8', 'AAA\nAAAA\n.AAA', 4, 1))
pet('bat', 'B=6c3c4c b=40202c E=ffe27a W=ffffff P=a85c6c', """
.B......B.
.BB....BB.
.BBBBBBBB.
.BBEBBEBB.
.BBEBBEBb.
.BBBBBBBb.
.BBWBBWBb.
..BBBBBb..
""", None, ('A=8a4c5c a=54283c', '.AAA\nAAAA\nAaAA\na.aA', 4, 1))
pet('pig', 'P=ffa4b8 p=d0688c E=241030 R=e03c58 G=5cb04c', """
....GG....
.P.RRRR.P.
.PPRRRRPP.
.PPPPPPPP.
.PEPPPPEP.
.PEPppPEP.
.PPpPPpPP.
.PPPppPPp.
.PPPPPPPp.
..PPPPPp..
""", ('d0688c', 2, 1, 2))
pet('squirrel', 'O=c87438 o=7c4030 C=ffe8c8 E=241030 A=8a5a3c a=54342c', """
.O...O.......
.OOOOO...OOO.
.OOOOO..OOOOO
.OEOOEO.OOOOO
.OEOOEO.OOOOo
.CCCCCC.OOOo.
..CCCC.OOOo..
.OAAAOOOOo...
.OCaCOOOo....
..OOOOOo.....
""", ('7c4030', 2, 1, 2))
pet('koala', 'G=a8c890 g=6c8c6c W=ecf4d8 E=241030 K=3c3c50 P=ffc0c8', """
GGG....GGG
GPGGGGGGPG
GGGGGGGGGG
.GGGGGGGG.
.GEGKKGEG.
.GEGKKGEg.
.GGGKKGGg.
..GWWWWg..
.GGWWWWGg.
.GGWWWWGg.
""", ('6c8c6c', 2, 1, 3))
pet('dino', 'G=5cd0a0 g=2c8c80 C=e8f8b0 E=241030 P=ff7c9c', """
...PPP......
..GGGGGG....
.GGGGGGGG...
.GGEGGEGG...
.GGEGGEGGP..
.GGGGGGGG...
..CCCCGGGP..
.GCCCCGGGGP.
..CCCCGGGGGG
..CCCGGGg.GG
""", ('2c8c80', 3, 2, 3))
pet('owl', 'B=4c4c98 b=2c2c68 F=d8d0f8 E=241030 Y=ffd24a', """
.B......B.
.BB....BB.
.BBBBBBBB.
.BFFBBFFB.
.FEEFFEEF.
.FEEFFEEF.
.BFFYYFFB.
BBBBYYBBBB
BBYBBBBYbB
.BBBYYBBb.
""", ('ffd24a', 2, 1, 2))
pet('panda', 'W=fffaf4 w=c0b0c8 K=342c44 E=ffffff G=7cb85c', """
KKK....KKK
KKWWWWWWKK
.WWWWWWWW.
.WKKWWKKW.
.WKEWWEKW.
.WWWKKWWw.
.WWWWWWWw.
KKKKKKKKKK
KKWWWWWWKK
.WWWWWWWw.
""", ('342c44', 2, 2, 3))
pet('pony', 'W=fff8fc w=c4b0dc E=241030 R=ff6a8a O=ffb040 G=6ad880 B=58b8ff Y=ffd24a', """
.....Y......
....RY......
...RRWWW....
..ROWWWWWW..
..OWWWEWEW..
..OGWWEWEW..
.RGWWWWWWW..
ROGBWWWWWW..
OGWWWWWW....
GBWWWWWWw...
.BWWWWWw....
""", ('c4b0dc', 3, 2, 2))
pet('specter', 'W=fff4ec w=c0a8d0 E=3a1c54 P=ffb0c0', """
...WWWWW..
..WWWWWWW.
.WWWWWWWWW
.WWEWWWEWw
.WWEWWWEWw
.WPWWWWWPw
.WWWWWWWWw
WWWWWWWWw.
.WWWWWWWw.
.W.WW.WW..
""")
pet('whale', 'B=5c8ce0 b=34509c W=e8f0ff E=18204c Y=ffe27a', """
....W.W......
.....W.......
..BBBBBBB..BB
.BBYBBBBBBBB.
BBBBBBBYBBBB.
BEBBBBBBBBBb.
BEBBBBBBBBb..
WWWWWWWBBb...
.WWWWWWWb....
""")
pet('raccoon', 'G=8c7c84 g=54485c K=2c2034 E=ffffff W=fff0e0 Y=c87c40', """
.G....G......
.GGGGGG...GG.
.GGGGGG..KKGG
.KKGGKK.GGKKG
.KEKKEK.KKGG.
.WWKKWW.GGK..
..WWWWGGGGg..
..YYYGGGGg...
..GGGGGGg....
""", ('2c2034', 2, 1, 2))
pet('otter', 'B=8a5c44 b=543430 C=f0d8b0 E=241030 K=241030 R=f0586c G=5cb04c', """
.BBBBBB......
.BBBBBBB.....
.BEBBEBB.....
.CCKKCCB.....
.CCCCCCB.....
..BBBBBBB..B.
.RRRRCBBB.BB.
.GRRGCBBBBBb.
..GGCCBBBBb..
""", ('543430', 2, 1, 2))
pet('tiger', 'O=f09840 o=b05c30 K=3a2430 W=fff4e0 E=241030', """
.O......O...
.OOOKKOOO...
.OOOKKOOO.O.
.KOOOOOOK.KO
.OOEOOEOO..O
.OOEOOEOO.OK
.KWWKKWWKOO.
..WWWWWWOKo.
..OKOOKOOOo.
..OOOOOOOo..
""", ('b05c30', 3, 1, 2))
pet('deer', 'B=b87448 b=74442c W=fff4e0 E=241030 R=e03c58 Y=e0b878', """
Y.Y...Y.Y..
YYR...RYY..
..Y...Y....
.BBBBBBB...
.BBBBBBB...
.BEBBBEB...
.BEBBBEB...
.BWWKKWWB..
..WWWWBBBb.
..WWBBWBBb.
..BBBWBBBb.
""".replace('KK', 'RR'), ('74442c', 2, 2, 2))
pet('phoenix', 'O=ff7c30 o=c83c34 Y=ffd24a E=241030 R=e83c40', """
...YR.Y...
....YRY...
..OOOOOO..
.OOOOOOOO.
.OOEOOEOO.
.OOEOOEYYY
.OOOOOOOO.
.OYYYYYOo.
Y.OYYYOo..
YR.OOOo...
""", ('ffd24a', 2, 1, 2), ('A=ffb43c a=e04c34', 'AA..\nAAA.\n.AAA\n..aA', 3, 4))
pet('crowncat', 'W=fff4e4 w=c8a8b8 Y=ffd24a R=e83858 E=3c68c8 P=ffa4b4', """
..Y.Y.Y.....
..YYRYY.....
.W.YYY.W....
.WWWWWWW....
.WWWWWWWW.W.
.WWEWWEWW.WW
.WWEWWEWW..W
.WWWPPWWw.WW
..RRRRRRWWW.
..WWYWWWWWw.
""", ('c8a8b8', 2, 1, 2))
pet('galaxy', 'B=5c3ca8 b=34207c P=c07cf8 Y=ffe27a E=8ce8ff C=e8d0ff', """
.Y...Y......
.YB.BY......
.BBBBBB.....
.BEBBEB.PPP.
.BEBBEBPPPP.
.BBBBBBBPP..
..CCCBYBBb..
.BCCCBBBBBb.
.BCCCBBYb.BP
..BBBBBb....
""", ('34207c', 3, 1, 2))
pet('swan', 'W=ffffff w=b8b8dc O=ff9c40 E=241030 K=241030', """
..WWWW......
.WWWWWW.....
OOWEWWW.....
OOWEWW......
...WWW......
...WW...WWW.
..WWWWWWWWWW
..WWWWWWWWWw
..WWwWWWWWw.
...WWWWWWw..
""", ('ff9c40', 2, 1, 2))
pet('griffin', 'W=fff4e0 w=c8a890 O=ffa030 E=241030 B=d8984c b=8c5434', """
..WWWWW.....
.WWWWWWW....
.WWEWWEWOO..
.WWEWWEWOO..
.WWWWWWWO...
..WWWWBBBB..
..WWBBBBBBb.
..BBBBBBBBbB
...BBBBBBb..
""", ('ffa030', 3, 2, 2), ('A=e8c080 a=a8683c', 'AA..\nAAAA\n.AAA\n..aA', 0, 2))
pet('ninetail', 'P=ffb0c8 p=d8688c W=fff8f4 E=8c1c3c R=e83858', """
.P....P..P...
.PP..PP.PWP.P
.PPPPPP.PPPPW
.PPRRPP.PPPPP
.PEPPEP.PPPPW
.PEPPEPPPPPPP
.WWWWWWPPPPp.
..WWWWPPPPp..
..WWPPPPPp...
..WWPPPPp....
""", ('d8688c', 3, 1, 2))
pet('moonrabbit', 'W=e0e0ff w=8c8cd0 P=ffd24a E=3c2c8c Y=ffe27a', """
.WW..WW...
.WY..WY...
.WY..WY...
.WWWWWWW..
WWWYYWWWW.
WWEWWWEWw.
WWEWWWEWw.
WWWWWWWWw.
.YYYYYYY..
WWWWWWWWw.
WWWWWWWw..
""", ('8c8cd0', 2, 1, 2))
pet('lavadrake', 'B=5c2c34 b=341824 Y=ff8a30 E=ffe27a C=ffb43c R=e83c30', """
.Y....Y......
.YY..YY......
.BBBBBBB..RY.
.BBRBBRB.RYY.
.BEBBEBBRYYY.
.BEBBEBBBYY..
.BBBBBBBBRb..
..CCCCBRBBBb.
.BCYYCBBBBBRb
.BCCCCBBBb.BY
..BBBBBBb....
""", ('341824', 3, 2, 3))
pet('icewolf', 'B=7cb8f0 b=3c68b8 W=f4fcff E=ffffff K=142850 C=c8f0ff', """
.B....B......
.BB..BB..C...
.BBBBBBCBCC..
.BBBBBBBCBC.B
.BEBBEBBBCBBB
.BEBBEBBBBBBb
.WWKKWWBBBBb.
..WWWWBBBBBb.
..WWBBBBBBb..
""", ('3c68b8', 3, 2, 3))
pet('cookiegolem', 'D=d09450 d=8c5430 K=5a3020 E=8cf0ff G=5cb0a0', """
..DDDDDDDD..
..DKDDDDKD..
..DDDDDDDD..
..DEEDDEEd..
DDDDDDDDDdDD
DKDGGGGGGdKD
DDDDKDDDDdDD
DDdDDDDKDdDd
..DDDDDDdd..
""", ('8c5430', 3, 2, 3))
pet('sphinx', 'Y=f0c048 y=b07c34 B=3c98a8 b=245c78 S=e8b078 E=241030', """
..BYBYBY....
.BYBYBYBY...
.YSSSSSSY...
.BSESSESB...
.YSESSESY...
.BSSSSSSB...
.YBSSSSBYYY.
.BYYYYYYYYYy
..YYBBYYYYYy
..YYYYYYYYy.
""", ('b07c34', 3, 1, 4))
pet('dough', 'D=fff0d0 d=d8b098 E=7c3c64 P=ffc0cc R=ff8ab0 Y=ffe27a', """
....R.Y.....
...YYRRYY...
..DDDDDDDD..
.DDDDDDDDDD.
DDDDEDDEDDDd
DDDDEDDEDDDd
DDPDDDDDDPDd
DDDDDRRDDDDd
.DDDDDDDDDd.
..dDDDDDDd..
""")
pet('cosmos', 'B=3c2c8c b=241c5c P=c07cf8 C=8ce8ff Y=ffe27a E=ffffff R=ff8ab0', """
...PPPPPP...
..PBBBBBBC..
.PBYBBBBRBC.
PBBBBBBBBBBC
PBBEBBBEBBBC
PBBEBBBEBBYC
RBBBBBBBBBBC
.RBYBBBRBBY.
..RBBBBBBY..
...RRYYYY...
""")
def draw(o, i):
    p, rows, f, wing = o; r = rows.strip('\n').split('\n'); w, h = max(map(len, r)), len(r); z = T(w + 20, h + 14); n = f[2] if f else 0; y = -h - n + (i if f else -3 + i * 2)
    if wing: wp, wr, wx, wy = wing; k = {**p, **pal(wp)}; q = max(map(len, wr.split('\n'))); z.put(-wx - q, y + wy + 2 * i, wr, k, flipy=i); z.put(wx, y + wy + 2 * i, wr, k, flip=True, flipy=i)
    if f: c, gap, n, fw = f; [z.put(k * gap - fw // 2 - (k > 0 and 0), -n, ['C' * fw] * n, {'C': c}) for k in (-1, 1)]
    z.put(-(w // 2), y, rows, p); return light(z).rim()
def person(o, i):
    p, rows, f, front, arm = o; r = rows.strip('\n').split('\n'); w, h = max(map(len, r)), len(r); z = T(w + 34, h + 20); c, gap, n, fw = f; d = i == 1
    if i == 2:
        q = [list(x.ljust(w, '.')) for x in r]
        for j in range(h - 1):
            for k in range(w):
                if q[j][k] == 'E' and q[j + 1][k] == 'E': q[j][k] = q[j][k - 1] if q[j][k - 1] != 'E' else q[j][k + 1]
        rows = '\n'.join(map(''.join, q))
    [z.put(k * gap - fw // 2, -n, ['C' * fw] * n, {'C': c}) for k in (-1, 1)]; z.put(-(w // 2), -h - n + d, rows, p)
    if arm: tool(z, arm[2], arm[0], arm[1] + d, arm[3], arm[4], arm[5])
    return light(z).rim()
def sheets(add):
    for n, o in PET.items(): [add(f'p_{n}_{i}', draw(o, i)) for i in (0, 1)]
    for n, o in NPC.items(): [add(f'npc_{n}_{i}', person(o, i)) for i in (0, 1, 2)]
FOE = {**PET, **{'n_' + k: v for k, v in NPC.items()}}
_d = draw
def draw(o, i): return person(o, i) if len(o) == 5 else _d(o, i)
