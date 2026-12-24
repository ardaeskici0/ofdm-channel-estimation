function fig = plot_results(results, params, field, y_label)
% PLOT_RESULTS  BER or MSE against SNR for every method and pilot spacing.
%
% FIELD is 'ber' or 'mse'. The first pilot spacing has solid lines and filled
% markers, the second has dashed lines and open markers.

colors = [0.00 0.45 0.70; 0.84 0.37 0.00; 0.00 0.62 0.45];   % one per method
markers = {'o', 's', '^'};
line_styles = {'-', '--'};                                   % one per spacing

fig = figure('Color', 'w');
for i = 1:numel(results)
    for m = 1:numel(params.methods)
        if i == 1
            fill_color = colors(m, :);
        else
            fill_color = 'none';
        end
        semilogy(params.snr_dB, results{i}.(field)(:, m), ...
            'LineStyle', line_styles{i}, 'Marker', markers{m}, ...
            'Color', colors(m, :), 'MarkerFaceColor', fill_color, ...
            'LineWidth', 2, 'DisplayName', ...
            sprintf('%s (L=%d)', params.methods{m}, results{i}.spacing));
        hold on;
    end
end
grid on;
set(gca, 'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, ...
    'MinorGridColor', [0.93 0.93 0.93], 'MinorGridAlpha', 1);
xlabel('SNR (dB)');
ylabel(y_label);
title([y_label ' by method and pilot spacing']);
legend('Location', 'southwest');
end
