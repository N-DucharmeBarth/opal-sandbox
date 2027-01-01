# Hosted results (fork, branch tmp-360-rss, runs 53201427829 and 53208713918)

Peak RSS of each round in MiB above the idle process, `dev/run-benchmark-ab.R`, 10 rounds:

```
=== log.pull-442 Model name:                              AMD EPYC 7763 64-Core Processor
io_yft_fn,base  209.1 208.2 207.6 214.0 213.7 207.5 195.6 207.8 207.5 208.5
io_yft_fn,head  228.2 214.2 228.4 228.6 228.3 228.2 228.7 228.4 228.2 228.6
io_yft_gr,base  207.4 207.7 207.5 207.7 207.0 207.3 207.4 195.9 213.2 218.9
io_yft_gr,head  228.3 210.7 228.4 228.7 228.3 228.4 228.2 228.2 228.5 228.1
=== log.same-dev Model name:                              AMD EPYC 9V45 96-Core Processor
io_yft_fn,base  213.0 209.1 207.5 214.0 213.6 207.4 207.7 207.7 207.4 210.4
io_yft_fn,head  207.7 207.7 207.6 207.6 202.7 214.1 208.0 207.8 207.6 207.8
io_yft_gr,base  207.4 207.3 205.6 207.3 207.4 207.8 207.7 207.2 213.7 213.7
io_yft_gr,head  207.6 203.8 213.9 208.4 200.0 207.9 201.7 209.2 207.8 209.4
=== log.with-three Model name:                              AMD EPYC 7763 64-Core Processor
io_yft_fn,base  228.3 228.2 220.1 214.2 228.4 213.8 228.5 214.6 228.2 228.7
io_yft_fn,head  207.4 200.1 199.0 193.2 196.1 198.8 198.7 202.9 200.1 199.9
io_yft_gr,base  228.0 228.3 228.4 228.2 228.5 228.3 228.4 228.2 228.0 213.6
io_yft_gr,head  190.7 202.4 198.8 198.7 206.7 208.3 199.4 196.4 198.9 214.3
```

The gate's child process (`child.R`): rise, collection interval, case, MB held, library, absolute peak RSS in MiB:

```
== c.pull-442 Model name:                              AMD EPYC 9V74 80-Core Processor
native 0 io_yft_fn 0 opal-base-lib med 593 [595, 593, 592]
native 0 io_yft_fn 0 opal-head-lib med 591 [591, 600, 590]
native 100000 io_yft_fn 0 opal-base-lib med 567 [564, 569, 567]
native 100000 io_yft_fn 0 opal-head-lib med 556 [561, 556, 552]
none 0 idle 0 opal-base-lib med 359 [360, 360, 359, 359, 359, 359, 359, 360]
none 0 idle 0 opal-head-lib med 359 [359, 360, 359, 359, 360, 359, 359, 359]
none 0 io_yft_fn 0 opal-base-lib med 553 [553, 553, 550, 555, 558]
none 0 io_yft_fn 0 opal-head-lib med 546 [546, 542, 544, 549, 546]
none 0 io_yft_fn 0.25 opal-base-lib med 567 [565, 568]
none 0 io_yft_fn 0.25 opal-head-lib med 558 [558, 558]
none 0 io_yft_fn 0.5 opal-base-lib med 541 [542, 541]
none 0 io_yft_fn 0.5 opal-head-lib med 556 [561, 551]
none 0 io_yft_fn 1 opal-base-lib med 556 [561, 552]
none 0 io_yft_fn 1 opal-head-lib med 556 [554, 558]
none 0 io_yft_fn 2 opal-base-lib med 557 [553, 560]
none 0 io_yft_fn 2 opal-head-lib med 555 [560, 549]
none 0 io_yft_fn 4 opal-base-lib med 552 [552, 552]
none 0 io_yft_fn 4 opal-head-lib med 553 [553, 552]
none 0 io_yft_fn 8 opal-base-lib med 560 [558, 562]
none 0 io_yft_fn 8 opal-head-lib med 562 [561, 562]
none 100000 io_yft_fn 0 opal-base-lib med 527 [528, 532, 527, 526, 518]
none 100000 io_yft_fn 0 opal-head-lib med 519 [528, 517, 518, 519, 528]
none 100000 io_yft_fn 0.5 opal-base-lib med 513 [513]
none 100000 io_yft_fn 0.5 opal-head-lib med 521 [521]
none 100000 io_yft_fn 2 opal-base-lib med 513 [513]
none 100000 io_yft_fn 2 opal-head-lib med 527 [527]
none 100000 io_yft_fn 8 opal-base-lib med 524 [524]
none 100000 io_yft_fn 8 opal-head-lib med 531 [531]
r 0 io_yft_fn 0 opal-base-lib med 590 [594, 590, 587]
r 0 io_yft_fn 0 opal-head-lib med 589 [587, 590, 589]
r 100000 io_yft_fn 0 opal-base-lib med 560 [560, 561, 558]
r 100000 io_yft_fn 0 opal-head-lib med 561 [551, 561, 569]
== c.same-dev Model name:                              AMD EPYC 7763 64-Core Processor
native 0 io_yft_fn 0 opal-base-lib med 587 [589, 587, 587]
native 0 io_yft_fn 0 opal-head-lib med 592 [594, 590, 592]
native 100000 io_yft_fn 0 opal-base-lib med 561 [572, 561, 555]
native 100000 io_yft_fn 0 opal-head-lib med 562 [562, 558, 568]
none 0 idle 0 opal-base-lib med 359 [359, 359, 359, 359, 359, 360, 359, 359]
none 0 idle 0 opal-head-lib med 359 [359, 359, 359, 359, 359, 359, 359, 359]
none 0 io_yft_fn 0 opal-base-lib med 551 [551, 545, 561, 558, 546]
none 0 io_yft_fn 0 opal-head-lib med 550 [548, 554, 550, 555, 548]
none 0 io_yft_fn 0.25 opal-base-lib med 558 [555, 561]
none 0 io_yft_fn 0.25 opal-head-lib med 562 [568, 557]
none 0 io_yft_fn 0.5 opal-base-lib med 541 [539, 544]
none 0 io_yft_fn 0.5 opal-head-lib med 547 [553, 542]
none 0 io_yft_fn 1 opal-base-lib med 557 [555, 559]
none 0 io_yft_fn 1 opal-head-lib med 558 [555, 561]
none 0 io_yft_fn 2 opal-base-lib med 554 [557, 551]
none 0 io_yft_fn 2 opal-head-lib med 553 [560, 547]
none 0 io_yft_fn 4 opal-base-lib med 556 [558, 554]
none 0 io_yft_fn 4 opal-head-lib med 552 [552, 552]
none 0 io_yft_fn 8 opal-base-lib med 558 [560, 556]
none 0 io_yft_fn 8 opal-head-lib med 562 [561, 562]
none 100000 io_yft_fn 0 opal-base-lib med 527 [532, 536, 527, 526, 527]
none 100000 io_yft_fn 0 opal-head-lib med 527 [516, 524, 534, 527, 535]
none 100000 io_yft_fn 0.5 opal-base-lib med 530 [530]
none 100000 io_yft_fn 0.5 opal-head-lib med 516 [516]
none 100000 io_yft_fn 2 opal-base-lib med 526 [526]
none 100000 io_yft_fn 2 opal-head-lib med 533 [533]
none 100000 io_yft_fn 8 opal-base-lib med 535 [535]
none 100000 io_yft_fn 8 opal-head-lib med 517 [517]
r 0 io_yft_fn 0 opal-base-lib med 590 [591, 581, 590]
r 0 io_yft_fn 0 opal-head-lib med 588 [588, 592, 586]
r 100000 io_yft_fn 0 opal-base-lib med 558 [550, 558, 566]
r 100000 io_yft_fn 0 opal-head-lib med 565 [569, 565, 563]
== c.with-three Model name:                              Intel(R) Xeon(R) 6973P-C
native 0 io_yft_fn 0 opal-base-lib med 592 [592, 597, 589]
native 0 io_yft_fn 0 opal-head-lib med 587 [587, 597, 587]
native 100000 io_yft_fn 0 opal-base-lib med 568 [568, 562, 568]
native 100000 io_yft_fn 0 opal-head-lib med 554 [553, 554, 554]
none 0 idle 0 opal-base-lib med 359 [360, 359, 359, 360, 359, 359, 359, 359]
none 0 idle 0 opal-head-lib med 359 [360, 359, 359, 359, 359, 359, 360, 359]
none 0 io_yft_fn 0 opal-base-lib med 550 [550, 555, 548, 549, 558]
none 0 io_yft_fn 0 opal-head-lib med 547 [547, 553, 544, 549, 544]
none 0 io_yft_fn 0.25 opal-base-lib med 560 [554, 566]
none 0 io_yft_fn 0.25 opal-head-lib med 549 [549, 549]
none 0 io_yft_fn 0.5 opal-base-lib med 556 [551, 562]
none 0 io_yft_fn 0.5 opal-head-lib med 564 [564, 564]
none 0 io_yft_fn 1 opal-base-lib med 549 [548, 550]
none 0 io_yft_fn 1 opal-head-lib med 559 [558, 559]
none 0 io_yft_fn 2 opal-base-lib med 555 [557, 552]
none 0 io_yft_fn 2 opal-head-lib med 556 [565, 547]
none 0 io_yft_fn 4 opal-base-lib med 555 [555, 555]
none 0 io_yft_fn 4 opal-head-lib med 553 [553, 553]
none 0 io_yft_fn 8 opal-base-lib med 560 [561, 559]
none 0 io_yft_fn 8 opal-head-lib med 560 [560, 559]
none 100000 io_yft_fn 0 opal-base-lib med 529 [525, 528, 534, 529, 529]
none 100000 io_yft_fn 0 opal-head-lib med 519 [520, 517, 518, 524, 519]
none 100000 io_yft_fn 0.5 opal-base-lib med 525 [525]
none 100000 io_yft_fn 0.5 opal-head-lib med 537 [537]
none 100000 io_yft_fn 2 opal-base-lib med 511 [511]
none 100000 io_yft_fn 2 opal-head-lib med 520 [520]
none 100000 io_yft_fn 8 opal-base-lib med 529 [529]
none 100000 io_yft_fn 8 opal-head-lib med 536 [536]
r 0 io_yft_fn 0 opal-base-lib med 592 [592, 592, 582]
r 0 io_yft_fn 0 opal-head-lib med 590 [588, 590, 593]
r 100000 io_yft_fn 0 opal-base-lib med 546 [544, 557, 546]
r 100000 io_yft_fn 0 opal-head-lib med 556 [556, 557, 552]
```

Resampled, equivalent code on both sides (limit +10%):

```
c.pull-442 state by chance: 99% -12.5% to 14.3%, over limit 3.90% | varied: 99% -4.4% to 3.4%, over 0.00% | rise of 25 MB caught 85.1%
c.same-dev state by chance: 99% -11.6% to 14.4%, over limit 3.26% | varied: 99% -4.9% to 4.8%, over 0.00% | rise of 25 MB caught 90.2%
c.with-three state by chance: 99% -9.6% to 10.7%, over limit 0.82% | varied: 99% -4.8% to 4.4%, over 0.00% | rise of 25 MB caught 88.6%
```
