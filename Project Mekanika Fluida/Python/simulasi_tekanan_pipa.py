import numpy as np
from scipy.integrate import solve_ivp

PS, P_MAX = 500.0, 700.0
V_BETA = 0.5
KV, KD0 = 6.0, 5.0
TS = 0.05
T_END = 30.0
SP0, SP1, T_SP = 200.0, 300.0, 5.0
T_DIST, KD_NAIK = 15.0, 1.2


def plant(t, y, u, kd):
    P = max(min(y[0], PS - 1e-6), 1e-6)
    qin = KV * u * np.sqrt(PS - P)
    qout = kd * np.sqrt(P)
    return [(qin - qout) / V_BETA]


def pid_sim(kp, ki, kd, loop=True):
    n = int(T_END / TS)
    P, I, e_prev = SP0, 0.0, 0.0
    u = KD0 * np.sqrt(SP0) / (KV * np.sqrt(PS - SP0))
    u_open = u
    hasil = []
    for k in range(n):
        t = k * TS
        sp = SP1 if t >= T_SP else SP0
        kdk = KD0 * (KD_NAIK if t >= T_DIST else 1.0)
        e = (sp - P) / P_MAX
        if loop:
            I = np.clip(I + ki * TS * e, 0.0, 1.0)
            u = np.clip(kp * e + I
                        + kd * (e - e_prev) / TS, 0.0, 1.0)
            e_prev = e
        else:
            u = u_open
        s = solve_ivp(plant, [0, TS], [P], args=(u, kdk),
                      rtol=1e-8, atol=1e-10)
        P = s.y[0, -1]
        hasil.append((t, sp, P, u))
    return np.array(hasil)


KP, KI, KDD = 2.0, 1.0, 0.0
h = pid_sim(KP, KI, KDD)
np.savetxt("respon_python.csv", h, delimiter=",",
           header="t,sp,P,u", comments="")
