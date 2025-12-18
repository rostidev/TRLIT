# TrLit 2.33
My ancient assembly language project from 1998.

To compile this code you should use the [A86](https://en.wikipedia.org/wiki/A86_(software)) assembler. The original documentation file `TRLIT.TXT` is written in Russian and encoded in the Cyrillic code page
[cp866](https://en.wikipedia.org/wiki/Code_page_866), that was popular in DOS.

This is my TSR (Terminate-and-Stay-Resident) program for DOS that was a useful driver of the Russian keyboard layout with transliteration of English letters and a few of their combinations into Russian letters.

```
        ╔══╤═══════════╤══════════════╤═══════════╤══════════════╗
        ║No│ По-русски │ По-английски │ По-русски │ По-английски ║
        ╟──┼───────────┼──────────────┼───────────┼──────────────╢
        ║ 1│     a     │      a       │     А     │      A       ║
        ║ 2│     б     │      b       │     Б     │      B       ║
        ║ 3│     в     │      v       │     В     │      V       ║
        ║ 4│     г     │      g       │     Г     │      G       ║
        ║ 5│     д     │      d       │     Д     │      D       ║
        ║ 6│     е     │      e       │     Е     │      E       ║
        ║ 7│     ё     │      jo/yo   │     Ё     │      JO/YO   ║
        ║ 8│     ж     │      zh      │     Ж     │      ZH      ║
        ║ 9│     з     │      z       │     З     │      Z       ║
        ║10│     и     │      i       │     И     │      I       ║
        ║11│     й     │      j/y     │     Й     │      J/Y     ║
        ║12│     к     │      k       │     К     │      K       ║
        ║13│     л     │      l       │     Л     │      L       ║
        ║14│     м     │      m       │     М     │      M       ║
        ║15│     н     │      n       │     Н     │      N       ║
        ║16│     о     │      o       │     О     │      O       ║
        ║17│     п     │      p       │     П     │      P       ║
        ║18│     р     │      r       │     Р     │      R       ║
        ║19│     с     │      s       │     С     │      S       ║
        ║20│     т     │      t       │     Т     │      T       ║
        ║21│     у     │      u       │     У     │      U       ║
        ║22│     ф     │      f       │     Ф     │      F       ║
        ║23│     х     │      x       │     Х     │      X       ║
        ║24│     ц     │      c       │     Ц     │      C       ║
        ║25│     ч     │      ch      │     Ч     │      CH      ║
        ║26│     ш     │      sh      │     Ш     │      SH      ║
        ║27│     щ     │      w       │     Щ     │      W       ║
        ║28│     ь     │      '       │     Ь     │      _       ║
        ║29│     ы     │      q       │     Ы     │      Q       ║
        ║30│     ъ     │      `       │     Ъ     │      ~       ║
        ║31│     э     │      \       │     Э     │      |       ║
        ║32│     ю     │      ju/yu   │     Ю     │      JU/YU   ║
        ║33│     я     │      ja/ya   │     Я     │      JA/YA   ║
        ╚══╧═══════════╧══════════════╧═══════════╧══════════════╝
```

I distributed this program as a freeware through the accidentally found [FTP server](http://ftp.elf.stuba.sk/pub/pc/utiltext/trlit233.arj) of Slovak University of Technology in Bratislava (STU) - I just uploaded
the ARJ archive into their uploads directory and they accepted each new version silently. Later it was repacked and copied by other sites that you can still find in the web.

I used this keyboard driver until about 2003. At that time, I increasingly had to write in Russian in Windows, mostly in web forums, but I was unable to re-implement this driver for that completely different OS.
That's why I have learned Russian touch-typing on any keyboard without transliteration and other weird tricks. In fact, I didn't even have to learn; I just started touch-typing after [Yuval (Johny) Ben-Hur](https://www.linkedin.com/in/yuvaljb/)
once told me I already knew how to type that way, but was either too afraid to try or simply too lazy.

Big problems lead to despondency, moderate problems force to look for solutions, and their absence just makes you lazy. That's why I didn't learn touch-typing in other languages as well as in Russian, yet.
