# Simulation architecture

The Flutter module `features/simulation` owns painters, a canvas, a controllable clock, and engines. Only the clock has behaviour. The other engines throw.

The Node gateway is the future authority. A second engine must not mark a bay occupied because the animation arrived there.

Default layout codes: A-01, A-02, A-03, A-04, B-01, B-02, plus one entry gate and one exit gate. EV, accessible, and VIP bays are represented in the slot type enum for later layouts.
