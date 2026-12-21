%% OPTIMAL SIZING AND PLACEMENT OF DG AND CAPACITOR IN 78-BUS RADIAL DISTRIBUTION 
% NETWORK USING DRIVER TRAINING BASED OPTIMIZATION (DTBO)
clear; clc; close all;

%% ------------------ OUTPUT FOLDER SETUP -----------------
outputFolder = 'output-78bus(real Pidari feeder)';
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

%% ------------------ FONT SETTINGS (Times New Roman, 12 pt) -----------------
set(groot, 'defaultAxesFontName', 'Times New Roman');
set(groot, 'defaultAxesFontSize', 12);
set(groot, 'defaultTextFontName', 'Times New Roman');
set(groot, 'defaultTextFontSize', 12);
set(groot, 'defaultLegendFontName', 'Times New Roman');
set(groot, 'defaultLegendFontSize', 12);

%% 1. SYSTEM PARAMETERS & BASE DATA
V_base = 11;        % Base Voltage in kV
S_base = 10;        % Base MVA (10 MVA = 10000 kVA)
Z_base = (V_base^2) / S_base; % Base Impedance in Ohms
pf = 0.85;          % Power Factor
sin_phi = sin(acos(pf));

% Line Data: [Branch_No, From_Bus, To_Bus, R_per_km, X_per_km, Length_km]
raw_line_data = [
    1,   1,  2, 0.2792, 0.12, 5.3;
    2,   2,  3, 0.2792, 0.12, 0.548;
    3,   3,  4, 0.9289, 0.14, 0.465;
    4,   4,  5, 0.9289, 0.14, 0.375;
    5,   5,  6, 0.2792, 0.12, 1.137;
    6,   6,  7, 0.2792, 0.12, 0.678;
    7,   3,  8, 0.5524, 0.13, 0.746;
    8,   8,  9, 0.2792, 0.12, 0.583;
    9,   9, 10, 0.5524, 0.13, 0.411;
    10, 10, 11, 0.9289, 0.14, 0.212;
    11, 10, 12, 0.9289, 0.14, 0.308;
    12, 12, 13, 0.9289, 0.14, 0.236;
    13, 13, 14, 0.9289, 0.14, 1.216;
    14, 14, 15, 0.9289, 0.14, 0.57;
    15, 14, 16, 0.9289, 0.14, 1.1;
    16,  9, 17, 0.2792, 0.12, 0.2;
    17, 17, 18, 0.9289, 0.14, 0.317;
    18, 17, 19, 0.2792, 0.12, 2.127;
    19, 19, 20, 0.2792, 0.12, 0.24;
    20, 20, 21, 0.2792, 0.12, 0.95;
    21, 21, 22, 0.2792, 0.12, 0.348;
    22, 22, 23, 0.2792, 0.12, 0.071;
    23, 23, 24, 0.2792, 0.12, 0.365;
    24, 24, 25, 0.2792, 0.12, 0.262;
    25, 25, 26, 0.2792, 0.12, 0.267;
    26, 26, 27, 0.9289, 0.14, 0.987;
    27, 26, 28, 0.2792, 0.12, 0.863;
    28, 28, 29, 0.2792, 0.12, 0.11;
    29, 29, 30, 0.9289, 0.14, 1.164;
    30, 29, 31, 0.2792, 0.12, 0.751;
    31, 31, 32, 0.2792, 0.12, 0.197;
    32, 32, 33, 0.2792, 0.12, 0.748;
    33, 20, 34, 0.9289, 0.14, 3.588;
    34, 34, 35, 0.9289, 0.14, 0.193;
    35, 31, 36, 0.9289, 0.14, 1.069;
    36, 36, 37, 0.9289, 0.14, 0.05;
    37, 36, 38, 0.9289, 0.14, 1;
    38, 38, 39, 0.9289, 0.14, 0.245;
    39, 38, 40, 0.9289, 0.14, 0.242;
    40, 40, 41, 0.9289, 0.14, 0.89;
    41, 41, 42, 0.9289, 0.14, 2.41;
    42, 33, 43, 0.2792, 0.12, 0.55;
    43, 43, 44, 0.9289, 0.14, 0.547;
    44, 43, 45, 0.2792, 0.12, 0.223;
    45, 45, 46, 0.2792, 0.12, 0.634;
    46, 46, 47, 0.2792, 0.12, 0.206;
    47, 47, 48, 0.2792, 0.12, 0.12;
    48, 48, 49, 0.5524, 0.13, 0.154;
    49, 49, 50, 0.5524, 0.13, 1.067;
    50, 50, 51, 0.2792, 0.12, 1.223;
    51, 50, 52, 0.5524, 0.13, 0.1;
    52, 52, 53, 0.5524, 0.13, 1.055;
    53, 53, 54, 0.5524, 0.13, 0.463;
    54, 54, 55, 0.5524, 0.13, 0.55;
    55, 55, 56, 0.5524, 0.13, 0.34;
    56, 56, 57, 0.5524, 0.13, 0.852;
    57, 56, 58, 0.5524, 0.13, 0.242;
    58, 48, 59, 0.2792, 0.12, 0.178;
    59, 59, 60, 0.2792, 0.12, 0.831;
    60, 60, 63, 0.5524, 0.13, 0.899;
    61, 60, 61, 0.2792, 0.12, 1.193;
    62, 61, 62, 0.5524, 0.13, 9.832;
    63, 61, 64, 0.2792, 0.12, 0.691;
    64, 64, 65, 0.2792, 0.12, 0.422;
    65, 65, 66, 0.2792, 0.12, 0.289;
    66, 66, 67, 0.2792, 0.12, 0.09;
    67, 66, 68, 0.2792, 0.12, 0.844;
    68, 68, 69, 0.2792, 0.12, 0.255;
    69, 68, 70, 0.2792, 0.12, 0.404;
    70, 70, 71, 0.2792, 0.12, 0.361;
    71, 71, 72, 0.2792, 0.12, 1.125;
    72, 72, 73, 0.2792, 0.12, 0.7;
    73, 73, 74, 0.9289, 0.14, 0.358;
    74, 74, 75, 0.9289, 0.14, 1.254;
    75, 73, 76, 0.9289, 0.14, 0.45;
    76, 76, 77, 0.9289, 0.14, 0.324;
    77, 77, 78, 0.9289, 0.14, 1.085
];

% Load Data: [Bus_No, Load_kVA]
raw_load_data = [
    1, 0; 2, 200; 3, 100; 4, 200; 5, 200; 6, 50; 7, 100; 8, 0; 9, 0; 10, 0;
    11, 200; 12, 200; 13, 300; 14, 0; 15, 200; 16, 50; 17, 0; 18, 200; 19, 50; 20, 0;
    21, 50; 22, 100; 23, 100; 24, 300; 25, 200; 26, 0; 27, 200; 28, 25; 29, 0; 30, 200;
    31, 0; 32, 200; 33, 50; 34, 200; 35, 100; 36, 0; 37, 100; 38, 0; 39, 100; 40, 100;
    41, 100; 42, 100; 43, 0; 44, 200; 45, 25; 46, 100; 47, 50; 48, 0; 49, 25; 50, 50;
    51, 100; 52, 100; 53, 200; 54, 200; 55, 100; 56, 0; 57, 200; 58, 200; 59, 150; 60, 0;
    61, 0; 62, 100; 63, 200; 64, 100; 65, 200; 66, 0; 67, 200; 68, 0; 69, 50; 70, 100;
    71, 25; 72, 200; 73, 50; 74, 200; 75, 200; 76, 0; 77, 200; 78, 200
];

nb = 78;                  % Total buses
nl = size(raw_line_data, 1); % Total lines

% Calculate per-unit Branch Resistances and Reactances
R = (raw_line_data(:, 4) .* raw_line_data(:, 6)) / Z_base;
X = (raw_line_data(:, 5) .* raw_line_data(:, 6)) / Z_base;

% Calculate per-unit Bus Load Active and Reactive Power
P_load_kW = raw_load_data(:, 2) * pf;
Q_load_kVAR = raw_load_data(:, 2) * sin_phi;

P_load_pu = P_load_kW / (S_base * 1000);
Q_load_pu = Q_load_kVAR / (S_base * 1000);

%% 2. CASE I: BASE CASE ANALYSIS
[V_base_case, P_loss_branch_I, ~] = run_power_flow(raw_line_data, R, X, P_load_pu, Q_load_pu, nb, nl);
P_loss_kW_I = P_loss_branch_I * (S_base * 1000);
Total_P_loss_I = sum(P_loss_kW_I);
[min_V_I, min_bus_I] = min(V_base_case);
VD_I = sum(abs(1 - V_base_case));

%% 3. OPTIMIZATION SETTINGS (DTBO ALGORITHM)
N_pop = 40;           % Population size
Max_Iter = 100;        % Maximum iterations

% Parameter Limits
num_caps = 3; num_dgs = 3;
cap_size_min = 100;  cap_size_max = 1200;  % kVAR
dg_size_min  = 200;  dg_size_max  = 2500;  % kW

%% 4. CASE II: CAPACITOR OPTIMIZATION ONLY
dim_II = num_caps * 2; % [Locations, Sizes]
lb_II = [2*ones(1, num_caps), cap_size_min*ones(1, num_caps)];
ub_II = [nb*ones(1, num_caps), cap_size_max*ones(1, num_caps)];

[best_score_II, best_pos_II, conv_II] = run_DTBO(@(x) obj_func(x, 'Cap', raw_line_data, R, X, P_load_pu, Q_load_pu, nb, nl, S_base), N_pop, Max_Iter, lb_II, ub_II, dim_II);

loc_II = round(best_pos_II(1:num_caps));
size_II = round(best_pos_II(num_caps+1:end));

% Power flow for Case II
Q_inj_II = zeros(nb, 1);
for k = 1:num_caps
    Q_inj_II(loc_II(k)) = Q_inj_II(loc_II(k)) + size_II(k) / (S_base * 1000);
end
[V_II, P_loss_branch_II, ~] = run_power_flow(raw_line_data, R, X, P_load_pu, Q_load_pu - Q_inj_II, nb, nl);
P_loss_kW_II = P_loss_branch_II * (S_base * 1000);
Total_P_loss_II = sum(P_loss_kW_II);
VD_II = sum(abs(1 - V_II));

%% 5. CASE III: DG OPTIMIZATION ONLY
dim_III = num_dgs * 2;
lb_III = [2*ones(1, num_dgs), dg_size_min*ones(1, num_dgs)];
ub_III = [nb*ones(1, num_dgs), dg_size_max*ones(1, num_dgs)];

[best_score_III, best_pos_III, conv_III] = run_DTBO(@(x) obj_func(x, 'DG', raw_line_data, R, X, P_load_pu, Q_load_pu, nb, nl, S_base), N_pop, Max_Iter, lb_III, ub_III, dim_III);

loc_III = round(best_pos_III(1:num_dgs));
size_III = round(best_pos_III(num_dgs+1:end));

% Power flow for Case III
P_inj_III = zeros(nb, 1);
for k = 1:num_dgs
    P_inj_III(loc_III(k)) = P_inj_III(loc_III(k)) + size_III(k) / (S_base * 1000);
end
[V_III, P_loss_branch_III, ~] = run_power_flow(raw_line_data, R, X, P_load_pu - P_inj_III, Q_load_pu, nb, nl);
P_loss_kW_III = P_loss_branch_III * (S_base * 1000);
Total_P_loss_III = sum(P_loss_kW_III);
VD_III = sum(abs(1 - V_III));

%% 6. CASE IV: CO-OPTIMIZATION OF DG AND CAPACITOR
dim_IV = (num_dgs + num_caps) * 2;
lb_IV = [2*ones(1, num_dgs + num_caps), dg_size_min*ones(1, num_dgs), cap_size_min*ones(1, num_caps)];
ub_IV = [nb*ones(1, num_dgs + num_caps), dg_size_max*ones(1, num_dgs), cap_size_max*ones(1, num_caps)];

[best_score_IV, best_pos_IV, conv_IV] = run_DTBO(@(x) obj_func(x, 'DG_Cap', raw_line_data, R, X, P_load_pu, Q_load_pu, nb, nl, S_base), N_pop, Max_Iter, lb_IV, ub_IV, dim_IV);

loc_dg_IV = round(best_pos_IV(1:num_dgs));
loc_cap_IV = round(best_pos_IV(num_dgs+1:num_dgs+num_caps));
size_dg_IV = round(best_pos_IV(num_dgs+num_caps+1:2*num_dgs+num_caps));
size_cap_IV = round(best_pos_IV(2*num_dgs+num_caps+1:end));

% Power flow for Case IV
P_inj_IV = zeros(nb, 1); Q_inj_IV = zeros(nb, 1);
for k = 1:num_dgs
    P_inj_IV(loc_dg_IV(k)) = P_inj_IV(loc_dg_IV(k)) + size_dg_IV(k) / (S_base * 1000);
end
for k = 1:num_caps
    Q_inj_IV(loc_cap_IV(k)) = Q_inj_IV(loc_cap_IV(k)) + size_cap_IV(k) / (S_base * 1000);
end
[V_IV, P_loss_branch_IV, ~] = run_power_flow(raw_line_data, R, X, P_load_pu - P_inj_IV, Q_load_pu - Q_inj_IV, nb, nl);
P_loss_kW_IV = P_loss_branch_IV * (S_base * 1000);
Total_P_loss_IV = sum(P_loss_kW_IV);
VD_IV = sum(abs(1 - V_IV));

%% 7. PLOTTING FIGURES

% Case I Figures
figure('Name', 'Case I - Voltage Profile');
plot(1:nb, V_base_case, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4); hold on;
plot(min_bus_I, min_V_I, 'rp', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
grid on; xlabel('Bus Number'); ylabel('Voltage (p.u.)');
title(['Case I: Base Case Voltage Profile (Min Vol: ', num2str(min_V_I, '%.4f'), ' p.u. at Bus ', num2str(min_bus_I), ')']);
legend('Bus Voltage', 'Min Voltage Bus', 'Location', 'SouthWest');
exportgraphics(gcf, fullfile(outputFolder, 'CaseI_Voltage_Profile.png'), 'Resolution', 300);

figure('Name', 'Case I - Power Loss');
bar(1:nl, P_loss_kW_I, 'FaceColor', [0.2 0.6 0.8]);
grid on; xlabel('Branch Number'); ylabel('Active Power Loss (kW)');
title(['Case I: Active Power Loss Across Branches (Total: ', num2str(Total_P_loss_I, '%.2f'), ' kW)']);
exportgraphics(gcf, fullfile(outputFolder, 'CaseI_Power_Loss.png'), 'Resolution', 300);

% Case II Figures
figure('Name', 'Case II - Voltage Comparison');
plot(1:nb, V_base_case, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nb, V_II, 'r-o', 'LineWidth', 1.5, 'MarkerSize', 3);
grid on; xlabel('Bus Number'); ylabel('Voltage (p.u.)');
title('Case II: Voltage Profile Comparison (Capacitor Optimization vs Case I)');
legend('Case I (Base)', 'Case II (Capacitor Opt)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseII_Voltage_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case II - Power Loss Comparison');
plot(1:nl, P_loss_kW_I, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nl, P_loss_kW_II, 'r-', 'LineWidth', 1.5);
grid on; xlabel('Branch Number'); ylabel('Power Loss (kW)');
title('Case II: Power Loss Comparison across Branches');
legend('Case I (Base)', 'Case II (Capacitor Opt)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseII_Power_Loss_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case II - DTBO Convergence');
plot(1:Max_Iter, conv_II, 'r-o', 'LineWidth', 1.5, 'MarkerSize', 4);
grid on; xlabel('Iteration'); ylabel('Objective Function Value');
title('Case II: DTBO Convergence Curve');
exportgraphics(gcf, fullfile(outputFolder, 'CaseII_DTBO_Convergence.png'), 'Resolution', 300);

% Case III Figures
figure('Name', 'Case III - Voltage Comparison');
plot(1:nb, V_base_case, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nb, V_III, 'g-s', 'LineWidth', 1.5, 'MarkerSize', 3);
grid on; xlabel('Bus Number'); ylabel('Voltage (p.u.)');
title('Case III: Voltage Profile Comparison (DG Optimization vs Case I)');
legend('Case I (Base)', 'Case III (DG Opt)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIII_Voltage_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case III - Power Loss Comparison');
plot(1:nl, P_loss_kW_I, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nl, P_loss_kW_III, 'g-', 'LineWidth', 1.5);
grid on; xlabel('Branch Number'); ylabel('Power Loss (kW)');
title('Case III: Power Loss Comparison across Branches');
legend('Case I (Base)', 'Case III (DG Opt)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIII_Power_Loss_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case III - DTBO Convergence');
plot(1:Max_Iter, conv_III, 'g-o', 'LineWidth', 1.5, 'MarkerSize', 4);
grid on; xlabel('Iteration'); ylabel('Objective Function Value');
title('Case III: DTBO Convergence Curve');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIII_DTBO_Convergence.png'), 'Resolution', 300);

% Case IV Figures
figure('Name', 'Case IV - Voltage Comparison');
plot(1:nb, V_base_case, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nb, V_IV, 'm-d', 'LineWidth', 1.5, 'MarkerSize', 3);
grid on; xlabel('Bus Number'); ylabel('Voltage (p.u.)');
title('Case IV: Voltage Profile Comparison (DG + Capacitor Optimization vs Case I)');
legend('Case I (Base)', 'Case IV (DG + Cap.)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIV_Voltage_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case IV - Power Loss Comparison');
plot(1:nl, P_loss_kW_I, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nl, P_loss_kW_IV, 'm-', 'LineWidth', 1.5);
grid on; xlabel('Branch Number'); ylabel('Power Loss (kW)');
title('Case IV: Power Loss Comparison across Branches');
legend('Case I (Base)', 'Case IV (DG + Cap.)');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIV_Power_Loss_Comparison.png'), 'Resolution', 300);

figure('Name', 'Case IV - DTBO Convergence');
plot(1:Max_Iter, conv_IV, 'm-o', 'LineWidth', 1.5, 'MarkerSize', 4);
grid on; xlabel('Iteration'); ylabel('Objective Function Value');
title('Case IV: DTBO Convergence Curve');
exportgraphics(gcf, fullfile(outputFolder, 'CaseIV_DTBO_Convergence.png'), 'Resolution', 300);

% Overall Comparative Figures
figure('Name', 'Voltage Profile Comparison - All Cases');
plot(1:nb, V_base_case, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nb, V_II, 'r-', 'LineWidth', 1.2);
plot(1:nb, V_III, 'g-', 'LineWidth', 1.2);
plot(1:nb, V_IV, 'm-', 'LineWidth', 1.8);
yline(0.95, 'k:', 'Min Limit (0.95 p.u.)', 'LineWidth', 1.2);
grid on; xlabel('Bus Number'); ylabel('Voltage (p.u.)');
title('Voltage Profile Comparison Across All Cases');
legend('Case I (Base)', 'Case II (Capacitor)', 'Case III (DG)', 'Case IV (DG + Cap.)', 'Location', 'SouthWest');
exportgraphics(gcf, fullfile(outputFolder, 'All_Cases_Voltage_Comparison.png'), 'Resolution', 300);

figure('Name', 'Power Loss Comparison - All Cases');
plot(1:nl, P_loss_kW_I, 'b--', 'LineWidth', 1.2); hold on;
plot(1:nl, P_loss_kW_II, 'r-', 'LineWidth', 1.2);
plot(1:nl, P_loss_kW_III, 'g-', 'LineWidth', 1.2);
plot(1:nl, P_loss_kW_IV, 'm-', 'LineWidth', 1.5);
grid on; xlabel('Branch Number'); ylabel('Active Power Loss (kW)');
title('Branch-wise Power Loss Comparison Across All Cases');
legend('Case I (Base)', 'Case II (Capacitor)', 'Case III (DG)', 'Case IV (DG + Cap.)');
exportgraphics(gcf, fullfile(outputFolder, 'All_Cases_Power_Loss_Comparison.png'), 'Resolution', 300);

figure('Name', 'Convergence Comparison');
plot(1:Max_Iter, conv_II, 'r-o', 'LineWidth', 1.2, 'MarkerSize', 3); hold on;
plot(1:Max_Iter, conv_III, 'g-s', 'LineWidth', 1.2, 'MarkerSize', 3);
plot(1:Max_Iter, conv_IV, 'm-d', 'LineWidth', 1.5, 'MarkerSize', 3);
grid on; xlabel('Iteration'); ylabel('Objective Function Value');
title('DTBO Optimization Convergence Comparison');
legend('Case II (Capacitor)', 'Case III (DG)', 'Case IV (DG + Cap.)');
exportgraphics(gcf, fullfile(outputFolder, 'All_Cases_Convergence_Comparison.png'), 'Resolution', 300);

%% 8. PRINT RESULTS TO COMMAND WINDOW

clc;
fprintf('=======================================================================================================\n');
fprintf('                           78-BUS RADIAL NETWORK ANALYSIS RESULTS SUMMARY\n');
fprintf('=======================================================================================================\n\n');

% Case I Results
fprintf('--- CASE I: BASE CASE ---\n');
fprintf('Minimum Bus Voltage  : %.4f p.u. (at Bus %d)\n', min_V_I, min_bus_I);
fprintf('Total Active Power Loss: %.2f kW\n', Total_P_loss_I);
fprintf('Voltage Deviation (VD) : %.4f\n\n', VD_I);

% Case II Results
fprintf('--- CASE II: CAPACITOR OPTIMIZATION ---\n');
fprintf('Optimal Capacitor Placement & Sizes:\n');
for k = 1:num_caps
    fprintf('  Capacitor %d -> Location: Bus %2d, Size: %4d kVAR\n', k, loc_II(k), size_II(k));
end
fprintf('Minimum Bus Voltage    : %.4f p.u.\n', min(V_II));
fprintf('Total Active Power Loss  : %.2f kW (Reduction: %.2f%%)\n', Total_P_loss_II, (Total_P_loss_I - Total_P_loss_II)/Total_P_loss_I*100);
fprintf('Voltage Deviation (VD)   : %.4f\n\n', VD_II);

% Case III Results
fprintf('--- CASE III: DG OPTIMIZATION ---\n');
fprintf('Optimal DG Placement & Sizes:\n');
for k = 1:num_dgs
    fprintf('  DG %d        -> Location: Bus %2d, Size: %4d kW\n', k, loc_III(k), size_III(k));
end
fprintf('Minimum Bus Voltage    : %.4f p.u.\n', min(V_III));
fprintf('Total Active Power Loss  : %.2f kW (Reduction: %.2f%%)\n', Total_P_loss_III, (Total_P_loss_I - Total_P_loss_III)/Total_P_loss_I*100);
fprintf('Voltage Deviation (VD)   : %.4f\n\n', VD_III);

% Case IV Results
fprintf('--- CASE IV: DG + CAPACITOR OPTIMIZATION ---\n');
fprintf('Optimal DG Placement & Sizes:\n');
for k = 1:num_dgs
    fprintf('  DG %d        -> Location: Bus %2d, Size: %4d kW\n', k, loc_dg_IV(k), size_dg_IV(k));
end
fprintf('Optimal Capacitor Placement & Sizes:\n');
for k = 1:num_caps
    fprintf('  Capacitor %d -> Location: Bus %2d, Size: %4d kVAR\n', k, loc_cap_IV(k), size_cap_IV(k));
end
fprintf('Minimum Bus Voltage    : %.4f p.u.\n', min(V_IV));
fprintf('Total Active Power Loss  : %.2f kW (Reduction: %.2f%%)\n', Total_P_loss_IV, (Total_P_loss_I - Total_P_loss_IV)/Total_P_loss_I*100);
fprintf('Voltage Deviation (VD)   : %.4f\n\n', VD_IV);

% Comparative Summary Table
fprintf('=======================================================================================================\n');
fprintf('                                   OVERALL COMPARISON TABLE\n');
fprintf('=======================================================================================================\n');
fprintf('Parameter               | Case I (Base) | Case II (Cap) | Case III (DG) | Case IV (DG + Cap)\n');
fprintf('-------------------------------------------------------------------------------------------------------\n');
fprintf('Min Voltage (p.u.)      | %13.4f | %13.4f | %13.4f | %18.4f\n', min(V_base_case), min(V_II), min(V_III), min(V_IV));
fprintf('Total Loss (kW)         | %13.2f | %13.2f | %13.2f | %18.2f\n', Total_P_loss_I, Total_P_loss_II, Total_P_loss_III, Total_P_loss_IV);
fprintf('Loss Reduction (%%)      |         0.00%% | %12.2f%% | %12.2f%% | %17.2f%%\n', ...
    (Total_P_loss_I - Total_P_loss_II)/Total_P_loss_I*100, ...
    (Total_P_loss_I - Total_P_loss_III)/Total_P_loss_I*100, ...
    (Total_P_loss_I - Total_P_loss_IV)/Total_P_loss_I*100);
fprintf('Voltage Deviation (VD)  | %13.4f | %13.4f | %13.4f | %18.4f\n', VD_I, VD_II, VD_III, VD_IV);
fprintf('Objective Function      | %13.4f | %13.4f | %13.4f | %18.4f\n', Total_P_loss_I, best_score_II, best_score_III, best_score_IV);
fprintf('=======================================================================================================\n');


%% 9. HELPER FUNCTIONS

% 9.1 BACKWARD-FORWARD SWEEP POWER FLOW
function [V, P_loss, Q_loss] = run_power_flow(line_data, R, X, P_net, Q_net, nb, nl)
    V = ones(nb, 1);
    tol = 1e-6;
    max_iter = 50;
    
    from_bus = line_data(:, 2);
    to_bus   = line_data(:, 3);
    
    P_loss = zeros(nl, 1);
    Q_loss = zeros(nl, 1);
    
    for iter = 1:max_iter
        V_old = V;
        I_inj = conj(complex(P_net, Q_net) ./ V);
        
        % Backward Sweep
        I_line = zeros(nl, 1);
        for b = nl:-1:1
            t = to_bus(b);
            I_line(b) = I_inj(t);
            % Add branch current downstream
            downstream_branches = find(from_bus == t);
            if ~isempty(downstream_branches)
                I_line(b) = I_line(b) + sum(I_line(downstream_branches));
            end
        end
        
        % Forward Sweep
        for b = 1:nl
            f = from_bus(b);
            t = to_bus(b);
            Z = complex(R(b), X(b));
            V(t) = V(f) - I_line(b) * Z;
        end
        
        if max(abs(abs(V) - abs(V_old))) < tol
            break;
        end
    end
    
    V = abs(V);
    
    % Calculate Losses
    for b = 1:nl
        P_loss(b) = (abs(I_line(b))^2) * R(b);
        Q_loss(b) = (abs(I_line(b))^2) * X(b);
    end
end

% 9.2 OBJECTIVE FUNCTION
function fit = obj_func(x, type, line_data, R, X, P_load_pu, Q_load_pu, nb, nl, S_base)
    P_net = P_load_pu;
    Q_net = Q_load_pu;
    
    switch type
        case 'Cap'
            loc = round(x(1:3));
            size_kvar = x(4:6);
            for k = 1:3
                Q_net(loc(k)) = Q_net(loc(k)) - (size_kvar(k) / (S_base * 1000));
            end
        case 'DG'
            loc = round(x(1:3));
            size_kw = x(4:6);
            for k = 1:3
                P_net(loc(k)) = P_net(loc(k)) - (size_kw(k) / (S_base * 1000));
            end
        case 'DG_Cap'
            loc_dg = round(x(1:3));
            loc_cap = round(x(4:6));
            size_dg = x(7:9);
            size_cap = x(10:12);
            for k = 1:3
                P_net(loc_dg(k)) = P_net(loc_dg(k)) - (size_dg(k) / (S_base * 1000));
                Q_net(loc_cap(k)) = Q_net(loc_cap(k)) - (size_cap(k) / (S_base * 1000));
            end
    end
    
    [V, P_loss_branch, ~] = run_power_flow(line_data, R, X, P_net, Q_net, nb, nl);
    P_loss_kW = sum(P_loss_branch) * (S_base * 1000);
    
    % Penalty for Voltage Violations (<0.95 or >1.05 p.u.)
    v_penalty = 0;
    for k = 1:nb
        if V(k) < 0.95
            v_penalty = v_penalty + 1000 * (0.95 - V(k))^2;
        elseif V(k) > 1.05
            v_penalty = v_penalty + 1000 * (V(k) - 1.05)^2;
        end
    end
    
    fit = P_loss_kW + v_penalty;
end

% 9.3 DRIVING TRAINING BASED OPTIMIZATION (DTBO) ALGORITHM
function [best_score, best_pos, convergence] = run_DTBO(obj_fn, N, Max_Iter, lb, ub, dim)
    % Initialize Population
    X = zeros(N, dim);
    for i = 1:dim
        X(:, i) = lb(i) + rand(N, 1) .* (ub(i) - lb(i));
    end
    
    fit = zeros(N, 1);
    for i = 1:N
        fit(i) = obj_fn(X(i, :));
    end
    
    [best_score, best_idx] = min(fit);
    best_pos = X(best_idx, :);
    
    convergence = zeros(Max_Iter, 1);
    
    for t = 1:Max_Iter
        for i = 1:N
            % Phase 1: Training by Instructor (Global Search)
            k_rand = randi(N);
            Instructor = X(k_rand, :);
            I = randi([1, 2]);
            
            if fit(k_rand) < fit(i)
                X_P1 = X(i, :) + rand(1, dim) .* (Instructor - I * X(i, :));
            else
                X_P1 = X(i, :) + rand(1, dim) .* (X(i, :) - Instructor);
            end
            
            % Boundary check
            X_P1 = max(X_P1, lb); X_P1 = min(X_P1, ub);
            fit_P1 = obj_fn(X_P1);
            if fit_P1 < fit(i)
                X(i, :) = X_P1;
                fit(i) = fit_P1;
            end
            
            % Phase 2: Patterning / Trainee Learning (Local Search)
            R = 0.05 * (1 - t/Max_Iter); % Decreasing range
            X_P2 = X(i, :) + (2*rand(1, dim) - 1) .* R .* (ub - lb);
            
            % Boundary check
            X_P2 = max(X_P2, lb); X_P2 = min(X_P2, ub);
            fit_P2 = obj_fn(X_P2);
            if fit_P2 < fit(i)
                X(i, :) = X_P2;
                fit(i) = fit_P2;
            end
        end
        
        [current_best, best_idx] = min(fit);
        if current_best < best_score
            best_score = current_best;
            best_pos = X(best_idx, :);
        end
        
        convergence(t) = best_score;
    end
end