# Round FR1 driver BAT: one unattended sitting, 17 cells.
arms = {
 'A': ('DK0330.EXE', 1, 0, 0),   # shipped default (0328 on), set explicitly
 'N': ('DK0330.EXE', 0, 0, 0),   # 0328 killswitch: post-0328 question on DX2-66
 'S': ('DK0330.EXE', 1, 1, 0),   # + 0330 single-clear
 'D': ('DK0330.EXE', 1, 0, 1),   # + 0316 dword tile copy
 'B': ('DK0330.EXE', 1, 1, 1),   # + both
 'W': ('DKA486.EXE', 1, 1, 1),   # engine -mtune=i486 + SDL -march/-mtune=i486, + both
 'U': ('DKT486.EXE', 1, 1, 1),   # -mtune=i486 build + both
 'O': ('DKO2.EXE',   1, 1, 1),   # -mtune=i486 -O2 build + both
}
order = list('ANSDBUWO') + ['A'] + list('OWUBDSNA')
L = ['@ECHO OFF','IF "%1"=="GO" GOTO run','COMMAND /E:2048 /C %0 GO','GOTO end',':run',
     'IF NOT EXIST LOGS\\NUL MD LOGS',
     'ECHO FR1 start > LOGS\\FRDONE.TXT',
     'IF EXIST DOSKUTSU.CFG COPY /Y DOSKUTSU.CFG LOGS\\FRCFG.BAK > NUL']
for i, a in enumerate(order, 1):
    exe, bs, sc, dw = arms[a]
    tag = 'F%02d%s' % (i, a)
    L += ['CALL CLRENV.BAT',
          'IF EXIST PROFILE.DAT DEL PROFILE.DAT',
          'COPY /Y FRCFG.CFG DOSKUTSU.CFG > NUL',
          'SET DOS_PORT_LOG_TAG=%s' % tag,
          'SET DOS_PORT_TAS_REPLAY=QAR1.TAS',
          'SET DOS_PORT_TAS_PRNG_SEED=12345',
          'SET DOS_PORT_TAS_AUTO_EXIT_TICK=30000',
          'SET DOS_PORT_PIN_NATIVE_MODE=1',
          'SET SDL_HINT_DOS_BG_BLANK_SKIP=%d' % bs,
          'SET SDL_HINT_DOS_SINGLE_CLEAR=%d' % sc,
          'SET SDL_HINT_DOS_TILE_DWORD_COPY=%d' % dw,
          'SET > LOGS\\%sE.TXT' % tag,
          'ECHO %s %s >> LOGS\\FRDONE.TXT' % (tag, exe),
          exe]
L += ['CALL CLRENV.BAT', 'IF EXIST LOGS\\FRCFG.BAK COPY /Y LOGS\\FRCFG.BAK DOSKUTSU.CFG > NUL', 'ECHO FR1 end >> LOGS\\FRDONE.TXT',
      'CD LOGS', '..\\FONTDUMP.COM', 'IF ERRORLEVEL 1 ECHO FONTDUMP FAILED >> FRDONE.TXT',
      'IF NOT ERRORLEVEL 1 ECHO FONTDUMP OK >> FRDONE.TXT', 'CD ..', ':end']
open('FR1.BAT','w', newline='').write('\r\n'.join(L) + '\r\n')
print(len(order), 'cells:', ' '.join('F%02d%s' % (i, a) for i, a in enumerate(order, 1)))
