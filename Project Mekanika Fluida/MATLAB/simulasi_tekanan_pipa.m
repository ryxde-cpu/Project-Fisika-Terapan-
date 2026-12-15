
clear;
clc;
close all;

% SIMULASI TEKANAN PIPA
% Fisika Terapan

% 1. PARAMETER SISTEM
PS = 500;
VB = 0.5;
KV = 8;
KD0 = 5;

TS = 0.05;
TEND = 30;

SP0 = 200;
SP1 = 300;
TSP = 5;

TDIST = 15;
KDNAIK = 1.20;

% 2. PARAMETER PI
KP = 0.0025;
KI = 0.0020;

% 3. KONDISI AWAL
U0 = KD0*sqrt(SP0)/(KV*sqrt(PS-SP0));

P = SP0;
I = 0;
u = U0;

n = round(TEND/TS);

% Penyimpanan data
H = zeros(n,4);

% 4. PROSES SIMULASI
for k = 1:n

    t = (k-1)*TS;

    % Setpoint
    if t < TSP
        sp = SP0;
    else
        sp = SP1;
    end

    % Gangguan beban
    if t >= TDIST
        kd = KD0*KDNAIK;
    else
        kd = KD0;
    end

    % Error tekanan
    error = sp-P;

    % Pengendali PI
    u_raw = U0 + KP*error + I;

    % Anti-windup
    Ibaru = I + KI*TS*error;

    if (u_raw > 0 && u_raw < 1) || ...
       (u_raw >= 1 && error < 0) || ...
       (u_raw <= 0 && error > 0)

        I = Ibaru;
    end

    % Bukaan katup
    u = U0 + KP*error + I;

    if u > 1
        u = 1;
    elseif u < 0
        u = 0;
    end

    % Model dinamika tekanan
    Pin = KV*u*sqrt(max(PS-P,0));
    Pout = kd*sqrt(max(P,0));

    dP = (Pin-Pout)/VB;

    % Integrasi Euler
    P = P + dP*TS;

    % Simpan hasil
    H(k,:) = [t sp P u];

end

% 5. GRAFIK TEKANAN
figure;

plot(H(:,1),H(:,2),'--');
hold on;
plot(H(:,1),H(:,3),'LineWidth',1.5);

xlabel('Waktu (s)');
ylabel('Tekanan (kPa)');
title('Monitoring Tekanan Pipa');

legend('Setpoint','Tekanan Aktual');
grid on;

% 6. GRAFIK BUKAAN KATUP
figure;

plot(H(:,1),H(:,4),'LineWidth',1.5);

xlabel('Waktu (s)');
ylabel('Bukaan Katup');
title('Pengendalian Katup PI');

ylim([0 1]);
grid on;

% 7. HASIL AKHIR
fprintf('Tekanan akhir = %.3f kPa\n',P);
fprintf('Bukaan katup = %.4f\n',u);
fprintf('Simulasi selesai.\n');

% ANALISIS KINERJA SIMULASI

% Data tekanan
waktu = H(:,1);
setpoint = H(:,2);
tekanan = H(:,3);

% Overshoot
Pmax = max(tekanan);
Mp = max(0, (Pmax - 300) / 300) * 100;

% Galat keadaan tunak
ess = abs(300 - tekanan(end));

% Waktu penetapan 2%
% WAKTU PENETAPAN RESPONS SETPOINT
indeksSetpoint = find(waktu >= 5 & waktu < 15);

waktuSetpoint = waktu(indeksSetpoint);
tekananSetpoint = tekanan(indeksSetpoint);

batasAtas = 306;
batasBawah = 294;

indeks = find( ...
    tekananSetpoint < batasBawah | ...
    tekananSetpoint > batasAtas);

if isempty(indeks)
    ts = 0;
elseif indeks(end) < length(waktuSetpoint)
    ts = waktuSetpoint(indeks(end)+1) - 5;
else
    ts = NaN;
end

fprintf('Waktu penetapan respons setpoint: %.4f s\n', ts);
