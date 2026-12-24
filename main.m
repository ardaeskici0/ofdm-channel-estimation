% MAIN  Compare OFDM channel estimators for pilot spacings of 4 and 8.
%
% Runs the full simulation and saves the figures to docs/figures and the
% numbers to results/results.csv.

clear; close all; clc;

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'src'), fullfile(root, 'plotting'));

params = default_params();
rng(params.seed);

results = cell(1, numel(params.pilot_spacings));
for i = 1:numel(params.pilot_spacings)
    fprintf('Pilot spacing L = %d\n', params.pilot_spacings(i));
    results{i} = run_simulation(params, params.pilot_spacings(i));
end

% Save the numbers
fid = fopen(fullfile(root, 'results', 'results.csv'), 'w');
fprintf(fid, 'pilot_spacing,snr_dB,method,ber,mse\n');
for i = 1:numel(results)
    for s = 1:numel(params.snr_dB)
        for m = 1:numel(params.methods)
            fprintf(fid, '%d,%d,%s,%.4e,%.4e\n', results{i}.spacing, ...
                params.snr_dB(s), params.methods{m}, ...
                results{i}.ber(s, m), results{i}.mse(s, m));
        end
    end
end
fclose(fid);

% Save the figures
fig_dir = fullfile(root, 'docs', 'figures');
fig = plot_results(results, params, 'ber', 'Bit error rate');
print(fig, fullfile(fig_dir, 'ber_vs_snr.png'), '-dpng', '-r150');
fig = plot_results(results, params, 'mse', 'Mean squared error');
print(fig, fullfile(fig_dir, 'mse_vs_snr.png'), '-dpng', '-r150');
for spacing = params.pilot_spacings
    fig = plot_channel_response(params, spacing, 20);
    name = sprintf('channel_response_L%d.png', spacing);
    print(fig, fullfile(fig_dir, name), '-dpng', '-r150');
end

fprintf('Done.\n');
