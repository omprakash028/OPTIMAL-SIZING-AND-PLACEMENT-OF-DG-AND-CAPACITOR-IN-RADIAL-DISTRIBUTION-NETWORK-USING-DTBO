%% ================================================================
%  COST-BENEFIT ANALYSIS: DG (Solar PV) and Capacitor Placement
%  11 kV Piradi Feeder - DTBO based optimization
%  Currency Unit: LAKH NPR (1 Lakh = NPR 100,000)
%  ================================================================
%  FIX NOTE: bar(categorical(caseNames), ...) was letting MATLAB
%  auto-sort categories ALPHABETICALLY ('DG + Capacitor' < 'DG Only'
%  because '+' sorts before 'O'), while the text() labels still used
%  the ORIGINAL loop index order. That mismatch caused bar heights
%  and printed labels to belong to different cases.
%  FIX: build one ordered categorical (caseNamesCat) that fixes the
%  category order to match caseNames, and use it everywhere instead
%  of calling categorical(caseNames) again inline.
%  ================================================================
clear; clc; close all;

%% ------------------ OUTPUT FOLDER SETUP -----------------
outputFolder = 'Cost_analysis';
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

%% ------------------ STEP 1: COST COMPONENTS / DATA -------------------
% --- Technical results (from Table 4.3 of thesis) ---
P_loss_base = 3995.96;   % kW, base case active power loss

caseNames = {'Capacitor Only', 'DG Only', 'DG + Capacitor'};

% FIX: fixed-order categorical so bar() never re-sorts alphabetically
caseNamesCat = categorical(caseNames, caseNames);

DG_kW    = [0,                    1400+1400+1400,   1371+1388+1388];   % kW (Solar PV)
Cap_kVAR = [1800*3,                0,                1418+1713+1600];    % kVAR
P_loss   = [1813.40,               839.46,           118.33];            % kW
PV_life  = [0,                     25,               25];               % years
Cap_life = [15,                    0,                15];               % years
nCases = numel(caseNames);

% --- Investment (capital) cost assumptions ---
% VERIFY / REPLACE with actual NEA or vendor quotations before finalizing
COST_PV_PER_KW    = 60000;   % NPR/kW installed (solar PV), lit. range $800-1200/kW
COST_CAP_PER_KVAR = 1920;     % NPR/kVAR installed (capacitor bank incl. switchgear), lit. range $5-15/kVAR

% --- Operating cost assumptions ---
OM_PV_PCT  = 0.015;   % 1.5%/year of PV capex
OM_CAP_PCT = 0.02;    % 2%/year of capacitor capex

% --- Benefit / savings assumptions ---
ENERGY_COST    = 11;     % NPR/kWh (NEA average energy purchase/generation cost)
LOAD_FACTOR    = 0.60;   % assumed feeder load factor
LSF = 0.3*LOAD_FACTOR + 0.7*LOAD_FACTOR^2;   % loss scaling factor
HOURS_PER_YEAR = 8760;

% --- Financial assumptions ---
DISCOUNT_RATE = 0.10;    % 10% base case discount/interest rate
LAKH = 1e5;               % 1 Lakh = NPR 100,000

%% ------------------ STEP 2: CORE FORMULAS (FUNCTIONS) -----------------
% see local functions crf(), presentValueAnnuity() at bottom of file

%% ------------------ STEP 3: CALCULATIONS PER CASE ----------------------
Investment_Lakh    = zeros(1,nCases);
ACC_Lakh           = zeros(1,nCases);   % Annualized Capital Cost
OM_annual_Lakh     = zeros(1,nCases);
EnergySaved_kWh    = zeros(1,nCases);
Savings_Lakh       = zeros(1,nCases);   % S
NetBenefit_Lakh    = zeros(1,nCases);   % NB = S - ACC - O&M
Payback_yrs        = zeros(1,nCases);
NPV_Lakh           = zeros(1,nCases);
BCR                = zeros(1,nCases);
LCOE_loss_NPRperkWh= zeros(1,nCases);   % levelized cost of loss reduction

for i = 1:nCases
    inv_pv  = DG_kW(i)    * COST_PV_PER_KW;
    inv_cap = Cap_kVAR(i) * COST_CAP_PER_KVAR;
    inv_total = inv_pv + inv_cap;

    om_annual = inv_pv*OM_PV_PCT + inv_cap*OM_CAP_PCT;

    % Annualized capital cost (Capital Recovery Factor), Step 2 formula
    acc_pv  = inv_pv  * crf(DISCOUNT_RATE, PV_life(i));
    acc_cap = inv_cap * crf(DISCOUNT_RATE, Cap_life(i));
    acc_total = acc_pv + acc_cap;

    % Annual energy loss savings, Step 2 formula: S = dPloss*Cenergy*8760*LSF
    delta_loss_kW = P_loss_base - P_loss(i);
    energy_saved_kWh = delta_loss_kW * HOURS_PER_YEAR * LSF;
    S = energy_saved_kWh * ENERGY_COST;

    % Net annual benefit: NB = S - ACC - O&M
    NB = S - acc_total - om_annual;

    % Payback period: PBP = Cinv / (S - O&M)
    if (S - om_annual) > 0
        payback = inv_total / (S - om_annual);
    else
        payback = NaN;
    end

    % NPV over project lifetime (using max asset life in that case)
    life = max(PV_life(i), Cap_life(i));
    t = 0:life;
    cashFlows = [-inv_total, repmat(S - om_annual, 1, life)];
    project_npv = sum(cashFlows ./ (1+DISCOUNT_RATE).^t);

    % Benefit-Cost Ratio (discounted benefits / discounted costs)
    tt = 1:life;
    disc_benefits = sum(S ./ (1+DISCOUNT_RATE).^tt);
    disc_costs = inv_total + sum(om_annual ./ (1+DISCOUNT_RATE).^tt);
    bcr = disc_benefits / disc_costs;

    % Levelized cost of loss reduction (NPR per kWh of loss saved)
    lcoe_loss = (acc_total + om_annual) / energy_saved_kWh;

    % Store (monetary values converted to Lakh NPR)
    Investment_Lakh(i)     = inv_total / LAKH;
    ACC_Lakh(i)            = acc_total / LAKH;
    OM_annual_Lakh(i)      = om_annual / LAKH;
    EnergySaved_kWh(i)     = energy_saved_kWh;
    Savings_Lakh(i)        = S / LAKH;
    NetBenefit_Lakh(i)     = NB / LAKH;
    Payback_yrs(i)         = payback;
    NPV_Lakh(i)            = project_npv / LAKH;
    BCR(i)                 = bcr;
    LCOE_loss_NPRperkWh(i) = lcoe_loss;
end

%% ------------------ STEP 3: RESULTS TABLE ----------------------
T = table(caseNames', Investment_Lakh', Savings_Lakh', OM_annual_Lakh', ...
          NetBenefit_Lakh', Payback_yrs', NPV_Lakh', BCR', LCOE_loss_NPRperkWh', ...
    'VariableNames', {'Case','Investment_Lakh','AnnualSavings_Lakh','AnnualOM_Lakh', ...
                       'NetAnnualBenefit_Lakh','PaybackYears','NPV_Lakh','BCR', ...
                       'LCOE_loss_NPRperkWh'});
disp(T)
writetable(T, 'cost_analysis_results.csv');

%% ------------------ BASE-CASE RESULT PLOTS ----------------------
figure('Position', [80 80 1300 900]);
sgtitle({'Cost-Benefit Analysis: DG (Solar PV) and Capacitor Placement', ...
         '11 kV Piradi Feeder (DTBO)  |  Currency Unit: Lakh NPR'}, ...
         'FontWeight','bold','FontSize',13);

colors = [0.30 0.45 0.69; 0.87 0.52 0.32; 0.33 0.66 0.41];

subplot(2,2,1)
b = bar(caseNamesCat, Investment_Lakh);
b.FaceColor = 'flat'; b.CData = colors;
ylabel('Investment Cost (Lakh NPR)')
title('Total Investment Cost by Case')
grid on; set(gca,'GridAlpha',0.3,'Layer','top')
ylim([0, max(Investment_Lakh)*1.15])   % FIX: headroom so top label doesn't hit title
for i = 1:nCases
    text(i, Investment_Lakh(i), sprintf('%.1f L', Investment_Lakh(i)), ...
        'HorizontalAlignment','center','VerticalAlignment','bottom')
end

subplot(2,2,2)
y = [Savings_Lakh; OM_annual_Lakh]';
b2 = bar(caseNamesCat, y, 'grouped');
b2(1).FaceColor = [0.30 0.45 0.69];
b2(2).FaceColor = [0.77 0.31 0.32];
ylabel('Lakh NPR / year')
title('Annual Savings vs O&M Cost')
grid on; set(gca,'GridAlpha',0.3,'Layer','top')
ylim([0, max(Savings_Lakh)*1.15])      % FIX: headroom
legend({'Annual Savings','Annual O&M'}, 'Location','northwest')

subplot(2,2,3)
b3 = bar(caseNamesCat, Payback_yrs);
b3.FaceColor = 'flat'; b3.CData = colors;
ylabel('Payback Period (years)')
title('Simple Payback Period by Case')
grid on; set(gca,'GridAlpha',0.3,'Layer','top')
ylim([0, max(Payback_yrs)*1.2])        % FIX: headroom
for i = 1:nCases
    text(i, Payback_yrs(i), sprintf('%.2f yr', Payback_yrs(i)), ...
        'HorizontalAlignment','center','VerticalAlignment','bottom')
end

subplot(2,2,4)
yyaxis left
bar((1:nCases)-0.15, NPV_Lakh, 0.3, 'FaceColor',[0.51 0.45 0.70])
ylabel('NPV (Lakh NPR)')
yyaxis right
bar((1:nCases)+0.15, BCR, 0.3, 'FaceColor',[0.39 0.71 0.80])
ylabel('Benefit-Cost Ratio')
xticks(1:nCases); xticklabels(caseNames)   % kept in original defined order
title('NPV and Benefit-Cost Ratio')
grid on; set(gca,'GridAlpha',0.3,'Layer','top')
legend({'NPV (Lakh NPR)','BCR'}, 'Location','northwest')

exportgraphics(gcf, fullfile(outputFolder, 'cost_analysis_plots.png'), 'Resolution', 300);

%% ------------------ LEVELIZED COST OF LOSS REDUCTION ----------------------
figure('Position', [100 100 700 500]);
b4 = bar(caseNamesCat, LCOE_loss_NPRperkWh);
b4.FaceColor = 'flat'; b4.CData = colors;
ylabel('NPR per kWh of loss avoided')
title('Levelized Cost of Loss Reduction by Case')
grid on; set(gca,'GridAlpha',0.3,'Layer','top')
ylim([0, max(LCOE_loss_NPRperkWh)*1.15])   % FIX: headroom
for i = 1:nCases
    text(i, LCOE_loss_NPRperkWh(i), sprintf('%.2f', LCOE_loss_NPRperkWh(i)), ...
        'HorizontalAlignment','center','VerticalAlignment','bottom')
end
exportgraphics(gcf, fullfile(outputFolder, 'levelized_cost_plot.png'), 'Resolution', 300);

%% ================================================================
%  STEP 4: SENSITIVITY ANALYSIS
%  (a) Payback & NPV vs Discount Rate (8% - 12%)
%  (b) Payback vs PV Cost variation (-20% to +20%)
%  ================================================================

% --- (a) Sensitivity to discount rate ---
rateRange = 0.08:0.005:0.12;
Payback_vs_rate = zeros(nCases, numel(rateRange));
NPV_vs_rate     = zeros(nCases, numel(rateRange));

for i = 1:nCases
    inv_pv  = DG_kW(i)*COST_PV_PER_KW;
    inv_cap = Cap_kVAR(i)*COST_CAP_PER_KVAR;
    inv_total = inv_pv + inv_cap;
    om_annual = inv_pv*OM_PV_PCT + inv_cap*OM_CAP_PCT;
    delta_loss_kW = P_loss_base - P_loss(i);
    S = delta_loss_kW*HOURS_PER_YEAR*LSF*ENERGY_COST;
    life = max(PV_life(i), Cap_life(i));

    for k = 1:numel(rateRange)
        r = rateRange(k);
        payback = inv_total / (S - om_annual);   % payback independent of discount rate (simple)
        Payback_vs_rate(i,k) = payback;

        t = 0:life;
        cashFlows = [-inv_total, repmat(S - om_annual, 1, life)];
        NPV_vs_rate(i,k) = sum(cashFlows ./ (1+r).^t) / LAKH;
    end
end

figure('Position', [100 100 1100 450]);
subplot(1,2,1)
plot(rateRange*100, NPV_vs_rate(1,:), '-o', 'LineWidth',1.5); hold on
plot(rateRange*100, NPV_vs_rate(2,:), '-s', 'LineWidth',1.5)
plot(rateRange*100, NPV_vs_rate(3,:), '-^', 'LineWidth',1.5)
xlabel('Discount Rate (%)'); ylabel('NPV (Lakh NPR)')
title('NPV Sensitivity to Discount Rate')
legend(caseNames, 'Location','best'); grid on

% --- (b) Sensitivity to PV cost (-20% to +20%), affects DG-containing cases ---
pvCostFactors = 0.8:0.05:1.2;   % -20% to +20%
Payback_vs_pvcost = zeros(nCases, numel(pvCostFactors));

for i = 1:nCases
    for k = 1:numel(pvCostFactors)
        costPV_k = COST_PV_PER_KW * pvCostFactors(k);
        inv_pv  = DG_kW(i)*costPV_k;
        inv_cap = Cap_kVAR(i)*COST_CAP_PER_KVAR;
        inv_total = inv_pv + inv_cap;
        om_annual = inv_pv*OM_PV_PCT + inv_cap*OM_CAP_PCT;
        delta_loss_kW = P_loss_base - P_loss(i);
        S = delta_loss_kW*HOURS_PER_YEAR*LSF*ENERGY_COST;
        Payback_vs_pvcost(i,k) = inv_total / (S - om_annual);
    end
end

subplot(1,2,2)
plot((pvCostFactors-1)*100, Payback_vs_pvcost(1,:), '-o', 'LineWidth',1.5); hold on
plot((pvCostFactors-1)*100, Payback_vs_pvcost(2,:), '-s', 'LineWidth',1.5)
plot((pvCostFactors-1)*100, Payback_vs_pvcost(3,:), '-^', 'LineWidth',1.5)
xlabel('Change in PV Cost (%)'); ylabel('Payback Period (years)')
title('Payback Sensitivity to Solar PV Cost')
legend(caseNames, 'Location','best'); grid on

sgtitle('Sensitivity Analysis')
exportgraphics(gcf, fullfile(outputFolder, 'sensitivity_analysis.png'), 'Resolution', 300);

%% ------------------ LOCAL FUNCTIONS ----------------------
function f = crf(rate, n)
    % Capital Recovery Factor
    if n == 0
        f = 0;
    else
        f = (rate*(1+rate)^n) / ((1+rate)^n - 1);
    end
end