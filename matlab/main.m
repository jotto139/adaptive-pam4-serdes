%% Adaptive PAM4 SerDes Receiver
% Behavioral modeling and characterization
% 112 Gbps single-lane PAM4 communication system

clear;
clc;
close all;

%% Simulation Parameters

rng(42);

bitRate = 112e9;
bitsPerSymbol = 2;
symbolRate = bitRate / bitsPerSymbol;
UI = 1 / symbolRate;

numBits = 100000;
numSymbols = numBits / bitsPerSymbol;

samplesPerSymbol = 100;
Fs = symbolRate * samplesPerSymbol;
Ts = 1 / Fs;

%% Voltage Parameters

voltageLevels = [0 0.3 0.6 0.9];
thresholds = [0.15 0.45 0.75];

%% Channel Parameters

fc = 20e9;
noiseStd = 0.030;

%% Display Simulation Parameters

fprintf('PAM4 SerDes Simulation\n');
fprintf('----------------------\n');
fprintf('Bit Rate: %.2f Gbps\n', bitRate/1e9);
fprintf('Symbol Rate: %.2f Gbaud\n', symbolRate/1e9);
fprintf('Unit Interval: %.3f ps\n', UI*1e12);
fprintf('Sampling Frequency: %.2f THz\n', Fs/1e12);
fprintf('Time Resolution: %.3f fs\n', Ts*1e15);
fprintf('Total Symbols: %d\n', numSymbols);
fprintf('Total Samples: %d\n', numSymbols*samplesPerSymbol);

%% Transmitter

[bits, symbols, txSignal] = transmitter( ...
    numBits, voltageLevels, samplesPerSymbol);

%% Transmitter Visualization

plotSymbols = 20;
plotSamples = plotSymbols * samplesPerSymbol;

t = (0:plotSamples-1) * Ts;

figure;

stairs(t*1e12, txSignal(1:plotSamples), ...
    'LineWidth', 1.5);

xlabel('Time (ps)');
ylabel('Voltage (V)');
title('112 Gbps PAM4 Transmitter Output');

ylim([-0.1 1.0]);
yticks(voltageLevels);

grid on;

%% Channel

[rxSignal, filteredSignal, noise] = channel( ...
    txSignal, fc, Fs, noiseStd);

%% Channel Visualization

figure;

subplot(3,1,1);

stairs(t*1e12, txSignal(1:plotSamples), ...
    'LineWidth', 1.5);

title('Ideal PAM4 Transmitter Output');
ylabel('Voltage (V)');
ylim([-0.15 1.05]);
grid on;

subplot(3,1,2);

plot(t*1e12, filteredSignal(1:plotSamples), ...
    'LineWidth', 1.5);

title('Channel Output — 20 GHz Low-Pass Filter');
ylabel('Voltage (V)');
ylim([-0.15 1.05]);
grid on;

subplot(3,1,3);

plot(t*1e12, rxSignal(1:plotSamples), ...
    'LineWidth', 1);

title('Received Signal — Channel Loss and AWGN');
xlabel('Time (ps)');
ylabel('Voltage (V)');
ylim([-0.15 1.05]);
grid on;

sgtitle('112 Gbps PAM4 Channel Characterization');

%% Receiver Parameters

samplePhase = 0.90;

%% Receiver

[rxBits, rxSymbols, sampledSignal] = receiver( ...
    rxSignal, thresholds, samplesPerSymbol, samplePhase);

%% Bit Error Rate

bitErrors = sum(bits ~= rxBits);

BER = bitErrors / numBits;

%% Symbol Error Rate

txSymbolIndices = round(symbols / 0.3);

symbolErrors = sum(txSymbolIndices ~= rxSymbols);

SER = symbolErrors / numSymbols;

%% Display Receiver Performance

fprintf('\nReceiver Performance\n');
fprintf('----------------------\n');
fprintf('Sampling Phase: %.2f UI\n', samplePhase);
fprintf('Bit Errors: %d\n', bitErrors);
fprintf('Symbol Errors: %d\n', symbolErrors);
fprintf('BER: %.6e\n', BER);
fprintf('SER: %.6e\n', SER);

%% Receiver Sampling Visualization

sampleIndex = floor(samplePhase * samplesPerSymbol) + 1;

sampleLocations = sampleIndex:samplesPerSymbol:plotSamples;

figure;

plot(t*1e12, rxSignal(1:plotSamples), ...
    'LineWidth', 1);

hold on;

plot(t(sampleLocations)*1e12, ...
    rxSignal(sampleLocations), ...
    'ro', 'MarkerFaceColor', 'r');

yline(thresholds(1), '--k');
yline(thresholds(2), '--k');
yline(thresholds(3), '--k');

xlabel('Time (ps)');
ylabel('Voltage (V)');
title('PAM4 Receiver Sampling and Decision Thresholds');

legend('Received Signal', 'Sampling Instants', ...
    'Location', 'best');

ylim([-0.15 1.05]);

grid on;
hold off;

%% Export Simulation Figures

figureDir = fullfile('..', 'results', 'figures', 'Baseline');

if ~exist(figureDir, 'dir')
    mkdir(figureDir);
end

exportgraphics(figure(1), ...
    fullfile(figureDir, 'transmitter.png'), ...
    'Resolution', 300);

exportgraphics(figure(2), ...
    fullfile(figureDir, 'channel_characterization.png'), ...
    'Resolution', 300);

exportgraphics(figure(3), ...
    fullfile(figureDir, 'receiver_sampling.png'), ...
    'Resolution', 300);

%% Eye Diagram Characterization

numTraces = 300;

eyeFig = figure('Color', 'w', ...
    'Position', [100 100 1500 500]);

tiledlayout(1,3, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

nexttile;

plotEye(txSignal, samplesPerSymbol, ...
    numTraces, 'Ideal PAM4');

nexttile;

plotEye(filteredSignal, samplesPerSymbol, ...
    numTraces, '20 GHz Channel');

nexttile;

plotEye(rxSignal, samplesPerSymbol, ...
    numTraces, '20 GHz Channel + AWGN');

sgtitle('112 Gbps PAM4 Eye Diagram Characterization', ...
    'FontSize', 16, 'FontWeight', 'bold');

%% Export Eye Diagram

exportgraphics(eyeFig, ...
    fullfile(figureDir, 'eye_comparison.png'), ...
    'Resolution', 300);

