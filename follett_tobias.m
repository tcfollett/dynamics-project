data = readmatrix('highway_data.csv', 'NumHeaderLines', 2);

m = 1600; rho = 1.22; A = 2.5; Cd = 0.3; Cr = 0.01; g = 9.81;

t = data(:,1);
v = data(:,2) * 0.44704;
dt = 1;

% acceleration 
a = zeros(size(v));
for j = 2:length(v)
    a(j) = (v(j) - v(j-1)) / dt;
end

% distance
s = zeros(size(v));
for j = 2:length(v)
    s(j) = s(j-1) + ((v(j) + v(j-1))/2) * (dt/1000);
end

% force balance
    % aero drag
Fd = 0.5 * rho * Cd * A * v.^2;
    % rolling resitance
Fr = zeros(size(v)); 
Fr(v > 0) = Cr * m * g;
    % net force
Fnet = m*a + Fd + Fr;
    % motive force
Fm = max(0, Fnet);
    % braking force
Fb = max(0, -Fnet);

% power
P = (Fm .* v) / 1000;
avg_P = mean(P);

% work
Wm = zeros(size(v));
Wb = zeros(size(v));
Wd = zeros(size(v)); 
Wr = zeros(size(v));
for j = 2:length(v)
    ds = s(j) - s(j-1);
    Wm(j) = Wm(j-1) + (Fm(j) + Fm(j-1))/2 * ds;
    Wb(j) = Wb(j-1) + (Fb(j) + Fb(j-1))/2 * ds;
    Wd(j) = Wd(j-1) + (Fd(j) + Fd(j-1))/2 * ds;
    Wr(j) = Wr(j-1) + (Fr(j) + Fr(j-1))/2 * ds;
end
Wi = Wm - (Wd + Wr);

% work per distance
Wm_per_km = Wm(end) / s(end);
Wd_per_km = Wd(end) / s(end);
Wr_per_km = Wr(end) / s(end);
Wi_per_km = Wi(end) / s(end);
Wb_per_km = Wb(end) / s(end);

% normalized fractions
Wi_frac = Wi(end) / Wm(end) * 100;
Wd_frac = Wd(end) / Wm(end) * 100;
Wr_frac = Wr(end) / Wm(end) * 100;

% braking recovery fraction
Wb_frac = Wb(end) / Wm(end) * 100;

% fuel economy
dist_miles = s(end) * 0.621371;
FE = (dist_miles / Wm(end)) * 125000;

%figure;
%subplot(4,1,1); plot(t, v, 'Color', [0.56 0.11 0.71]); ylabel('v (m/s)'); grid on;    % purple
%subplot(4,1,2); plot(t, a, 'Color', [0.09 0.75 0.81]); ylabel('a (m/s^2)'); grid on;  % cyan
%subplot(4,1,3); plot(t, s, 'Color', [0.89 0.55 0.11]); ylabel('s (km)'); grid on;     % amber
%xlabel('Time (s)')

%figure;
%plot(t, P, 'Color', [0.84 0.15 0.56]); ylabel('P (kW)'); xlabel('Time (s)'); grid on; % magenta

figure('Position', [100 100 800 200]);
plot(t, P, 'Color', [0.85 0.33 0.10]); ylabel('P (kW)'); xlabel('Time (s)'); grid on;

fprintf('\n%-22s %10s %8s\n', 'Component', 'kJ/km', '%');
fprintf('%s\n', repmat('-', 1, 42));
fprintf('%-22s %10.1f %8.1f\n', 'Motive (Wm)',           Wm_per_km, 100.0);
fprintf('%-22s %10.1f %8.1f\n', 'Inertia (Wi)',          Wi_per_km, Wi_frac);
fprintf('%-22s %10.1f %8.1f\n', 'Aero drag (Wd)',        Wd_per_km, Wd_frac);
fprintf('%-22s %10.1f %8.1f\n', 'Rolling resist. (Wr)', Wr_per_km, Wr_frac);
fprintf('%-22s %10.1f %8.1f\n', 'Braking (Wb)',          Wb_per_km, Wb_frac);
fprintf('%s\n', repmat('-', 1, 42));
fprintf('Max fuel economy: %.1f mpg\n', FE);
fprintf('Avg power: %.2f kW   Peak power: %.2f kW\n', mean(P), max(P));