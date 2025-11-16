% SleepMemoryReplay_ScienceFairBoard_G0toG5.m
% Paste-and-run single MATLAB script.
%
% Produces exactly the graphs your group listed:
%   G0: ADHD noise visual (mechanism illustration)
%   G1: Accuracy vs replay strength (threshold effect)
%   G2: Uniform vs selective replay (structure > quantity)
%   G3: Burst vs distributed replay (sleep architecture effect)
%   G4: Intervention comparison (can structure compensate?)
%   G5: Nap duration sweet spot (non-linear optimization)
%
% Outputs: PNG + CSV into /plots

clear; clc; close all;

%% 0) Board-friendly styling
set(groot, 'defaultFigureColor', 'w');
set(groot, 'defaultAxesColor', 'w');
set(groot, 'defaultAxesXColor', 'k');
set(groot, 'defaultAxesYColor', 'k');
set(groot, 'defaultTextColor', 'k');
set(groot, 'defaultAxesFontSize', 11);
set(groot, 'defaultAxesColorOrder', lines(7));

rng(1);
if ~exist("plots","dir"), mkdir("plots"); end
EXPORT_DPI = 300;
keepFiguresOpen = true;

%% 1) Global parameters
params.numMemories   = 60;
params.memoryLength  = 12;

% Daytime forgetting (drift toward uncertainty + occasional noise)
params.dayStepsTotal     = 30;
params.uncertaintyDrift  = 0.04;   % drift toward 0.5 each step
params.noiseProbDay      = 0.01;   % random flip-like noise

% Retrieval threshold
params.threshold = 0.45;

% Trials (for CIs)
params.numTrials = 120;

%% 2) Base configs (night sleep)
% cfg fields: replayStrength, numReplays, replayNoiseProb, targetedReplay, targetFrac, fragDrift, fragNoiseProb
normal = makeCfg(0.18, 220, 0.00, false, 0.25, 0.00, 0.00);
adhd   = makeCfg(0.10,  90, 0.03, false, 0.25, 0.01, 0.005);

% Interventions
adhdNoiseHelp = adhd;  adhdNoiseHelp.replayNoiseProb = 0.015;
adhdSelective = adhd;  adhdSelective.targetedReplay = true; adhdSelective.targetFrac = 0.25;

%% 3) Helper schedules (same total replay, different timing)
K = 10; % number of "sleep bins" (time windows)

% Distributed: evenly spaced replay across all bins
schedule_distributed = repmat(floor(adhd.numReplays / K), 1, K);
schedule_distributed(1:mod(adhd.numReplays, K)) = schedule_distributed(1:mod(adhd.numReplays, K)) + 1;

% Bursty: front-loaded replay (same total)
schedule_bursty = zeros(1, K);
burstBins = 2; % first 2 bins contain most replay
schedule_bursty(1:burstBins) = floor(adhd.numReplays / burstBins);
schedule_bursty(1:mod(adhd.numReplays, burstBins)) = schedule_bursty(1:mod(adhd.numReplays, burstBins)) + 1;

%% =========================
% GRAPH 0: ADHD NOISE VISUAL
%% =========================
t = linspace(0, 10, 500);
base = sin(2*pi*0.9*t) .* (0.9 + 0.1*cos(2*pi*0.1*t));
neurotypical = base;
adhd_trace   = base + 0.35*randn(size(base));

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
plot(t, neurotypical, 'LineWidth', 1.7); hold on;
plot(t, adhd_trace,   'LineWidth', 1.2);
hold off;
xlabel('Time (arbitrary units)');
ylabel('Replay activation strength');
title('G0: Replay Signal Variability (Neurotypical vs ADHD-like Noise)');
legend({'Neurotypical (smooth)','ADHD-like (signal + noise)'}, 'Location','southwest');
grid on;
exportgraphics(fig, fullfile("plots","G0_ADHD_noise_visual.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% =========================================
% GRAPH 1: Accuracy vs Replay Strength (sweep)
%% =========================================
strengthGrid = linspace(0, 0.25, 18);
G1_mean = zeros(size(strengthGrid));
G1_sem  = zeros(size(strengthGrid));

sweepTrials = 120;
cfgG1 = normal;
cfgG1.numReplays = 160;
cfgG1.replayNoiseProb = 0.00;
cfgG1.targetedReplay  = false;
cfgG1.fragDrift = 0.00; cfgG1.fragNoiseProb = 0.00;

for i = 1:numel(strengthGrid)
    cfgG1.replayStrength = strengthGrid(i);
    tmp = zeros(sweepTrials,1);

    for tt = 1:sweepTrials
        memories = generateMemories(params.numMemories, params.memoryLength);
        stored   = wakeStore(memories);
        stored   = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
        stored = sleepScheduled(stored, memories, cfgG1, cfgG1.numReplays);
        tmp(tt) = computeAccuracyPattern(stored, memories, params.threshold);
    end

    G1_mean(i) = mean(tmp);
    G1_sem(i)  = std(tmp) / sqrt(sweepTrials);
end

writetable(table(strengthGrid', G1_mean', G1_sem', ...
    'VariableNames', {'ReplayStrength','MeanAccuracy','SEM'}), ...
    fullfile("plots","G1_accuracy_vs_replay_strength.csv"));

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
errorbar(strengthGrid, G1_mean, 1.96*G1_sem, '-o', 'LineWidth', 1.3);
xlabel('Replay strength (reactivation magnitude)');
ylabel('Recall accuracy (pattern)');
title('G1: Accuracy vs Replay Strength (Threshold Effect, 95% CI)');
ylim([0 1]); grid on;
exportgraphics(fig, fullfile("plots","G1_accuracy_vs_replay_strength.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% ==========================================
% GRAPH 2: Uniform vs Selective Replay (budget)
%% ==========================================
G2_names = ["Uniform replay","Selective replay"];
G2_cfg_uniform  = adhd; G2_cfg_uniform.targetedReplay = false;
G2_cfg_selective= adhd; G2_cfg_selective.targetedReplay = true; G2_cfg_selective.targetFrac = 0.25;

G2_acc = zeros(params.numTrials, 2);

for ttrial = 1:params.numTrials
    memories = generateMemories(params.numMemories, params.memoryLength);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, G2_cfg_uniform, schedule_distributed);
    G2_acc(ttrial,1) = computeAccuracyPattern(stored, memories, params.threshold);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, G2_cfg_selective, schedule_distributed);
    G2_acc(ttrial,2) = computeAccuracyPattern(stored, memories, params.threshold);
end

[G2_mean, G2_sem, G2_sd] = summarize(G2_acc);
saveSummary(G2_names, G2_mean, G2_sd, G2_sem, "G2_uniform_vs_selective.csv");

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
bar(G2_mean); hold on;
errorbar(1:2, G2_mean, 1.96*G2_sem, 'LineStyle','none');
hold off;
set(gca,'XTickLabel', G2_names);
ylabel('Recall accuracy (pattern)');
title('G2: Uniform vs Selective Replay (Same Total Replay, 95% CI)');
ylim([0 1]);
exportgraphics(fig, fullfile("plots","G2_uniform_vs_selective.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% ===========================================
% GRAPH 3: Burst vs Distributed Replay (timing)
%% ===========================================
G3_names = ["Bursty timing","Distributed timing"];
G3_acc = zeros(params.numTrials, 2);

cfgG3 = adhd;
cfgG3.targetedReplay = false;
cfgG3.numReplays = sum(schedule_distributed);

for ttrial = 1:params.numTrials
    memories = generateMemories(params.numMemories, params.memoryLength);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, cfgG3, schedule_bursty);
    G3_acc(ttrial,1) = computeAccuracyPattern(stored, memories, params.threshold);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, cfgG3, schedule_distributed);
    G3_acc(ttrial,2) = computeAccuracyPattern(stored, memories, params.threshold);
end

[G3_mean, G3_sem, G3_sd] = summarize(G3_acc);
saveSummary(G3_names, G3_mean, G3_sd, G3_sem, "G3_burst_vs_distributed.csv");

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
bar(G3_mean); hold on;
errorbar(1:2, G3_mean, 1.96*G3_sem, 'LineStyle','none');
hold off;
set(gca,'XTickLabel', G3_names);
ylabel('Recall accuracy (pattern)');
title('G3: Timing Matters (Same Total Replay, 95% CI)');
ylim([0 1]);
exportgraphics(fig, fullfile("plots","G3_burst_vs_distributed.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% ==========================================
% GRAPH 4: Intervention Comparison (recovery)
%% ==========================================
G4_names = ["Neurotypical","ADHD baseline","ADHD + structured replay"];
G4_acc = zeros(params.numTrials, 3);

cfg_ADHD_baseline = adhd;
sched_ADHD_baseline = schedule_bursty;

cfg_ADHD_struct = adhdNoiseHelp;
cfg_ADHD_struct.targetedReplay = true;
cfg_ADHD_struct.targetFrac = 0.25;
sched_ADHD_struct = schedule_distributed;

for ttrial = 1:params.numTrials
    memories = generateMemories(params.numMemories, params.memoryLength);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepScheduled(stored, memories, normal, normal.numReplays);
    G4_acc(ttrial,1) = computeAccuracyPattern(stored, memories, params.threshold);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, cfg_ADHD_baseline, sched_ADHD_baseline);
    G4_acc(ttrial,2) = computeAccuracyPattern(stored, memories, params.threshold);

    stored = wakeStore(memories);
    stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, params.dayStepsTotal);
    stored = sleepWithSchedule(stored, memories, cfg_ADHD_struct, sched_ADHD_struct);
    G4_acc(ttrial,3) = computeAccuracyPattern(stored, memories, params.threshold);
end

[G4_mean, G4_sem, G4_sd] = summarize(G4_acc);
saveSummary(G4_names, G4_mean, G4_sd, G4_sem, "G4_intervention_comparison.csv");

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
bar(G4_mean); hold on;
errorbar(1:3, G4_mean, 1.96*G4_sem, 'LineStyle','none');
hold off;
set(gca,'XTickLabel', G4_names);
xtickangle(15);
ylabel('Recall accuracy (pattern)');
title('G4: Can Structure Compensate for ADHD-like Noise? (95% CI)');
ylim([0 1]);
exportgraphics(fig, fullfile("plots","G4_intervention_comparison.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% ==========================================
% GRAPH 5: Nap Duration vs Retention (sweet spot)
%% ==========================================
nap.durationSet = [0 20 50 90];
nap.napTimeFrac = 0.50;
nap.replaysPerMinute = 1.0;

nap.replayBudget = adhd.numReplays;
nap.baseNapCfg   = adhd;
nap.baseNightCfg = adhd;

nap.short  = struct('strengthMult',0.85,'noise',0.020,'targeted',true, 'targetFrac',0.30,'inertiaSteps',0,'inertiaNoise',0.00);
nap.medium = struct('strengthMult',1.10,'noise',0.012,'targeted',true, 'targetFrac',0.20,'inertiaSteps',0,'inertiaNoise',0.00);
nap.long   = struct('strengthMult',1.00,'noise',0.030,'targeted',false,'targetFrac',0.50,'inertiaSteps',2,'inertiaNoise',0.02);

G5_mean = zeros(1, numel(nap.durationSet));
G5_sem  = zeros(1, numel(nap.durationSet));

sweepTrials = 100;
for d = 1:numel(nap.durationSet)
    tmp = zeros(sweepTrials,1);

    for tt = 1:sweepTrials
        memories = generateMemories(params.numMemories, params.memoryLength);
        stored   = wakeStore(memories);

        preSteps  = round(nap.napTimeFrac * params.dayStepsTotal);
        postSteps = params.dayStepsTotal - preSteps;

        stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, preSteps);
        [stored, remainingBudget] = applyNapOnly_Budgeted(stored, memories, nap.durationSet(d), nap);
        stored = applyDayForgetting(stored, params.uncertaintyDrift, params.noiseProbDay, postSteps);

        nightCfg = nap.baseNightCfg;
        nightCfg.numReplays = remainingBudget;
        stored = sleepScheduled(stored, memories, nightCfg, nightCfg.numReplays);

        tmp(tt) = computeAccuracyPattern(stored, memories, params.threshold);
    end

    G5_mean(d) = mean(tmp);
    G5_sem(d)  = std(tmp) / sqrt(sweepTrials);
end

writetable(table(nap.durationSet', G5_mean', G5_sem', ...
    'VariableNames', {'NapMinutes','MeanAccuracy','SEM'}), ...
    fullfile("plots","G5_nap_duration_sweet_spot.csv"));

fig = figure('Color','w'); set(fig,'Renderer','opengl'); set(fig,'InvertHardcopy','off');
bar(G5_mean); hold on;
errorbar(1:numel(G5_mean), G5_mean, 1.96*G5_sem, 'LineStyle','none');
hold off;
set(gca,'XTickLabel', ["No nap","Short","Medium","Long"]);
ylabel('Recall accuracy (pattern)');
title('G5: Nap Duration Sweet Spot (Budgeted Replay, 95% CI)');
ylim([0 1]);
exportgraphics(fig, fullfile("plots","G5_nap_duration_sweet_spot.png"), "Resolution", EXPORT_DPI);
if ~keepFiguresOpen, close(fig); end

%% Console summary
disp(" ");
disp("G2 mean (Uniform vs Selective):"); disp(G2_mean);
disp("G3 mean (Bursty vs Distributed):"); disp(G3_mean);
disp("G4 mean (Neurotypical, ADHD, ADHD+Structured):"); disp(G4_mean);
disp("G5 mean (No, Short, Medium, Long):"); disp(G5_mean);
disp("Done. Check /plots for PNGs + CSVs.");

%% ===================== Local Functions =====================

function cfg = makeCfg(replayStrength, numReplays, replayNoiseProb, targetedReplay, targetFrac, fragDrift, fragNoiseProb)
    cfg = struct("replayStrength", replayStrength, "numReplays", numReplays, ...
        "replayNoiseProb", replayNoiseProb, "targetedReplay", targetedReplay, ...
        "targetFrac", targetFrac, "fragDrift", fragDrift, "fragNoiseProb", fragNoiseProb);
end

function memories = generateMemories(numMemories, memoryLength)
    memories = randi([0 1], numMemories, memoryLength);
end

function stored = wakeStore(memories)
    stored = 0.10 + 0.80 * double(memories);
end

function stored = applyDayForgetting(stored, driftRate, noiseProb, timeSteps)
    for k = 1:timeSteps
        stored = stored + driftRate * (0.5 - stored);
        if noiseProb > 0
            m = rand(size(stored)) < noiseProb;
            stored(m) = 1 - stored(m);
        end
    end
    stored = min(max(stored,0),1);
end

function stored = sleepScheduled(stored, memories, cfg, numReplays)
    stored = replayMemories(stored, memories, cfg, numReplays);
    stored = min(max(stored,0),1);
end

function stored = sleepWithSchedule(stored, memories, cfg, scheduleVec)
    K = numel(scheduleVec);
    for k = 1:K
        if scheduleVec(k) > 0
            stored = replayMemories(stored, memories, cfg, scheduleVec(k));
        end
        if k < K && (cfg.fragDrift > 0 || cfg.fragNoiseProb > 0)
            stored = applyDayForgetting(stored, cfg.fragDrift, cfg.fragNoiseProb, 1);
        end
    end
    stored = min(max(stored,0),1);
end

function stored = replayMemories(stored, originalMemories, cfg, numReplays)
    n = size(originalMemories,1);
    L = size(originalMemories,2);

    if cfg.targetedReplay
        certainty = mean(abs(stored - 0.5), 2);
        [~, order] = sort(certainty, 'ascend');
        k = max(1, round(cfg.targetFrac * n));
        pool = order(1:k);
    else
        pool = 1:n;
    end

    for i = 1:numReplays
        idx = pool(randi(numel(pool)));
        target = double(originalMemories(idx,:));
        stored(idx,:) = stored(idx,:) + cfg.replayStrength .* (target - stored(idx,:));

        if cfg.replayNoiseProb > 0
            mask = rand(1, L) < cfg.replayNoiseProb;
            stored(idx,mask) = 1 - stored(idx,mask);
        end
    end
end

function [stored, remainingBudget] = applyNapOnly_Budgeted(stored, memories, napMinutes, nap)
    remainingBudget = nap.replayBudget;
    if napMinutes <= 0
        return;
    end

    if napMinutes <= 30
        rules = nap.short;
    elseif napMinutes <= 60
        rules = nap.medium;
    else
        rules = nap.long;
    end

    napReplaysWanted = round(napMinutes * nap.replaysPerMinute);
    napReplays = min(napReplaysWanted, remainingBudget);
    remainingBudget = remainingBudget - napReplays;

    napCfg = nap.baseNapCfg;
    napCfg.replayStrength  = napCfg.replayStrength * rules.strengthMult;
    napCfg.replayNoiseProb = rules.noise;
    napCfg.targetedReplay  = rules.targeted;
    napCfg.targetFrac      = rules.targetFrac;
    napCfg.fragDrift = 0.00; napCfg.fragNoiseProb = 0.00;

    stored = sleepScheduled(stored, memories, napCfg, napReplays);

    if rules.inertiaSteps > 0 && rules.inertiaNoise > 0
        stored = applyDayForgetting(stored, 0.00, rules.inertiaNoise, rules.inertiaSteps);
    end
end

function acc = computeAccuracyPattern(stored, originalMemories, threshold)
    retrieved = stored > threshold;
    original  = logical(originalMemories);
    acc = sum(all(retrieved == original, 2)) / size(originalMemories,1);
end

function [m, sem, sd] = summarize(X)
    m   = mean(X,1);
    sd  = std(X,0,1);
    sem = sd ./ sqrt(size(X,1));
end

function saveSummary(names, meanVals, sdVals, semVals, filename)
    T = table(names', meanVals', sdVals', semVals', ...
        'VariableNames', {'Condition','MeanAccuracy','StdAccuracy','SemAccuracy'});
    writetable(T, fullfile("plots", filename));
end
