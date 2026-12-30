function plotEye(signal, samplesPerSymbol, numTraces, plotTitle)

% PLOTEYE Generate a two-UI eye diagram.

%% Eye Diagram Parameters

windowLength = 2 * samplesPerSymbol;
timeUI = (0:windowLength-1) / samplesPerSymbol;

numTraces = min(numTraces, ...
    floor(length(signal)/samplesPerSymbol)-1);

%% Generate Eye Diagram

hold on;

for k = 1:numTraces

    startIndex = (k-1)*samplesPerSymbol + 1;
    endIndex = startIndex + windowLength - 1;

    segment = signal(startIndex:endIndex);

    plot(timeUI, segment, ...
        'Color', [0.1 0.45 0.75], ...
        'LineWidth', 0.35);

end

%% Decision Thresholds

yline(0.15, '--k', 'LineWidth', 1);
yline(0.45, '--k', 'LineWidth', 1);
yline(0.75, '--k', 'LineWidth', 1);

%% Formatting

xlabel('Time (UI)');
ylabel('Voltage (V)');
title(plotTitle);

xlim([0 2]);
ylim([-0.15 1.05]);
yticks(0:0.15:0.9);

grid on;
box on;
hold off;

end