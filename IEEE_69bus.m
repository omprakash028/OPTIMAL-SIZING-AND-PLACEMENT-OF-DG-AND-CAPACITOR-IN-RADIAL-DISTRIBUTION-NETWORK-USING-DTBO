%% OPTIMAL SIZING AND PLACEMENT OF DG AND CAPACITOR IN IEEE 69-BUS RADIAL DISTRIBUTION 
% NETWORK USING DRIVER TRAINING BASED OPTIMIZATION (DTBO)
clear; clc; close all;

%% ------------------ OUTPUT FOLDER SETUP -----------------
outputFolder = 'output-69bus(IEEE)';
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

%% 1. SYSTEM PARAMETERS & BASE DATA (IEEE 69-BUS SYSTEM)
V_base = 12.66;     % Base Voltage in kV
S_base = 10;        % Base MVA (10 MVA = 10000 kVA)
Z_base = (V_base^2) / S_base; % Base Impedance in Ohms

% Line Data: [Branch_No, From_Bus, To_Bus, R_in_Ohms, X_in_Ohms]
raw_line_data = [
    1,   1,  2, 0.0005, 0.0012; 2,   2,  3, 0.0005, 0.0012; 3,   3,  4, 0.0015, 0.0036;
    4,   4,  5, 0.0251, 0.0294; 5,   5,  6, 0.3660, 0.1864; 6,   6,  7, 0.3811, 0.1941;
    7,   7,  8, 0.0922, 0.0470; 8,   8,  9, 0.0493, 0.0251; 9,   9, 10, 0.8190, 0.2707;
   10,  10, 11, 0.1872, 0.0619;11,  11, 12, 0.7114, 0.2351;12,  12, 13, 1.0300, 0.3400;
   13,  13, 14, 1.0440, 0.3450;14,  14, 15, 1.0580, 0.3496;15,  15, 16, 0.1966, 0.0650;
   16,  16, 17, 0.3744, 0.1238;17,  17, 18, 0.0047, 0.0016;18,   4, 19, 0.0160, 0.0156;
   19,  19, 20, 0.2223, 0.2135;20,  20, 21, 0.3323, 0.3191;21,  21, 22, 0.2409, 0.2313;
   22,  22, 23, 0.5092, 0.2480;23,  23, 24, 0.8980, 0.4380;24,  24, 25, 0.8980, 0.4380;
   25,  25, 26, 0.2990, 0.1460;26,  26, 27, 0.3094, 0.1510;27,   3, 28, 0.0044, 0.0108;
   28,  28, 29, 0.0640, 0.1565;29,  29, 30, 0.3978, 0.1315;30,  30, 31, 0.0702, 0.0232;
   31,  31, 32, 0.3510, 0.1160;32,  32, 33, 0.8390, 0.2816;33,  33, 34, 1.7080, 0.5646;
   34,  34, 35, 1.4740, 0.4860;35,   3, 36, 0.0044, 0.0108;36,  36, 37, 0.0640, 0.1565;
   37,  37, 38, 0.1053, 0.1230;38,  38, 39, 0.0304, 0.0355;39,  39, 40, 0.0018, 0.0021;
   40,  40, 41, 0.7283, 0.8509;41,  41, 42, 0.3100, 0.3623;42,  42, 43, 0.0410, 0.0478;
   43,  43, 44, 0.0092, 0.0116;44,  44, 45, 0.1089, 0.1373;45,  45, 46, 0.0009, 0.0012;
   46,   4, 47, 0.0034, 0.0084;47,  47, 48, 0.0851, 0.2083;48,  48, 49, 0.2898, 0.7091;
   49,  49, 50, 0.0822, 0.2011;50,   8, 51, 0.0928, 0.0473;51,  51, 52, 0.3319, 0.1114;
   52,   9, 53, 0.1740, 0.0886;53,  53, 54, 0.2030, 0.1034;54,  54, 55, 0.2842, 0.1447;
   55,  55, 56, 0.2813, 0.1433;56,  56, 57, 1.5900, 0.5337;57,  57, 58, 0.7837, 0.2630;
   58,  58, 59, 0.3042, 0.1006;59,  59, 60, 0.3861, 0.1172;60,  60, 61, 0.5075, 0.2585;
   61,  61, 62, 0.0974, 0.0496;62,  62, 63, 0.1450, 0.0738;63,  63, 64, 0.7105, 0.3619;
   64,  64, 65, 1.0410, 0.5302;65,  11, 66, 0.2012, 0.0665;66,  66, 67, 0.0047, 0.0016;
   67,  12, 68, 0.7394, 0.2444;68,  68, 69, 0.0047, 0.0016
];

% Load Data: [Bus_No, P_load_kW, Q_load_kVAR]
raw_load_data = [
     1,   0,   0;  2,   0,   0;  3,   0,   0;  4,   0,   0;  5,   0,   0;
     6, 2.6, 2.2;  7, 40.4, 30;  8,  75,  54;  9,  30,  22; 10,  28,  19;
    11, 145, 104; 12, 145, 104; 13,   8, 5.5; 14,   8, 5.5; 15,   0,   0;
    16, 45.5, 30; 16,  60,  35; 18,  60,  35; 19,   0,   0; 20,   1, 0.6;
    21, 114,  81; 22,   5, 3.5; 23,   0,   0; 24,  28,  20; 25,   0,   0;
    26,  14,  10; 27,  14,  10; 28,  26, 18.6;29,  26, 18.6;30,   0,   0;
    31,   0,   0; 32,   0,   0; 33,  14,  10; 34, 19.5, 14; 35,   6, 4.3;
    36,  26, 18.55;37, 26, 18.55;38,  0,   0; 39,  24,  17; 40,  24,  17;
    41, 1.2,   1; 42,   0,   0; 43,   6, 4.3; 44,   0,   0; 45, 39.22, 26.3;
    46, 39.22, 26.3; 47, 0,  0; 48,  79, 56.4;49, 384.7, 274.5; 50, 384.7, 274.5;
    51, 40.5, 28.3; 52, 3.6, 2.7; 53, 4.35, 3.5; 54, 26.4, 19; 55, 24, 17.2;
    56,   0,   0; 57,   0,   0; 58,   0,   0; 59, 100,  72; 60,   0,   0;
    61, 1244,888; 62,  32,  23; 63,   0,   0; 64, 227, 162; 65,  59,  42;
    66,  18,  13; 67,  18,  13; 68,  28,  20; 69,  28,  20
];

nb = 69;                     % Total buses
nl = size(raw_line_data, 1); % Total lines

% Calculate per-unit Branch Resistances and Reactances
R = raw_line_data(:, 4) / Z_base;
X = raw_line_data(:, 5) / Z_base;

% Calculate per-unit Bus Load Active and Reactive Power
P_load_kW = raw_load_data(:, 2);
Q_load_kVAR = raw_load_data(:, 3);

P_load_pu = P_load_kW / (S_base * 1000);
Q_load_pu = Q_load_kVAR / (S_base * 1000);

%% 2. CASE I: BASE CASE ANALYSIS
[V_base_case, P_loss_branch_I, ~] = run_power_flow(raw_line_data, R, X, P_load_pu, Q_load_pu, nb, nl);
P_loss_kW_I = P_loss_branch_I * (S_base * 1000);
Total_P_loss_I = sum(P_loss_kW_I);
[min_V_I, min_bus_I] = min(V_base_case);
VD_I = sum(abs(1 - V_base_case));

%% 3. OPTIMIZATION SETTINGS (DTBO ALGORITHM)
N_pop = 40;            % Population size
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
fprintf('                           IEEE 69-BUS RADIAL NETWORK ANALYSIS RESULTS SUMMARY\n');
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
fprintf('--- CASE IV: DG & CAPACITOR CO-OPTIMIZATION ---\n');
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