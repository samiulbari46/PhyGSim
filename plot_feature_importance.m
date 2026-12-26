clear; clc; close all;

if ispc
    nasRoot = '\\129.108.228.60\sbari';
elseif ismac
    nasRoot = '/Volumes/sbari';
else
    nasRoot = '/temp/sbari';
end
dataDir = fullfile(nasRoot, 'PhyGSim', 'importance');

patients = [2301 2302 2304 2306 2307 2308 2309 2313 2401];
features = {'heart_rate','stress','energy','intensity','steps','sleep_state','activity_type'};
labels   = {'Heart Rate','Stress Level','Kcal','Intensity','Step Count','Sleep State','Activity Type'};

scaleToMax   = true;
smoothMethod = 'gaussian';
smoothWindow = 9;
showRaw      = true;

nP = numel(patients);
nF = numel(features);
for p = 1:nP
    T = readtable(fullfile(dataDir, sprintf('%d.csv', patients(p))));
    T = sortrows(T(T.minutes >= -120 & T.minutes <= 0, :), 'minutes');
    X = T{:, features};
    if p == 1
        minutes = T.minutes;
        allData = nan(numel(minutes), nF, nP);
    end
    assert(isequal(T.minutes, minutes), 'Time steps differ for patient %d', patients(p));
    if scaleToMax
        m = max(X, [], 1);
        m(m <= 0) = NaN;
        X = X ./ m;
    end
    allData(:, :, p) = X;
end

avgCurve    = mean(allData, 3, 'omitnan');
smoothCurve = smoothdata(avgCurve, 1, smoothMethod, smoothWindow);

colors = [
      0  128  204;   % Heart Rate
    255    0    0;   % Stress Level
    255  128    0;   % Kcal
      0  158    0;   % Intensity
    160   85  210;   % Step Count
    165   65   48;   % Sleep State
    255   80  200    % Activity Type
] / 255;

styles = {'-', '-', '-', '-', '-', '--', '--'};

labels = {'Heart Rate', 'Stress Level Value', ...
          'Kcal', 'Intensity', 'Step Count', ...
          'Sleep State', 'Activity Type'};

fig = figure('Color', 'w', ...
             'Position', [100 100 1162 400]);

ax = axes('Position', [0.082 0.145 0.899 0.795]);

hold on;

h = gobjects(1, nF);

for j = 1:nF
    h(j) = plot(minutes, smoothCurve(:, j), ...
        'LineStyle', styles{j}, ...
        'Color', colors(j, :), ...
        'LineWidth', 1.5);
end

hold off;
grid on;
box on;

xlim([-126 3]);
ylim([0.025 0.835]);

xticks(-120:20:0);
yticks(0.1:0.1:0.8);

xlabel('Minutes before Prediction', 'FontSize', 13);
ylabel('Attention (Feature Importance)', 'FontSize', 13);

set(ax, ...
    'FontName', 'DejaVu Sans', ...
    'FontSize', 11, ...
    'LineWidth', 0.8, ...
    'GridLineStyle', '--', ...
    'GridColor', [0.65 0.65 0.65], ...
    'GridAlpha', 0.35, ...
    'TickDir', 'out', ...
    'Color', 'w');

legend(h, labels, ...
    'Location', 'west', ...
    'FontSize', 11, ...
    'Color', 'w', ...
    'EdgeColor', [0.85 0.85 0.85]);

exportgraphics(fig, 'Feature_Importance.png', ...
    'Resolution', 600);
