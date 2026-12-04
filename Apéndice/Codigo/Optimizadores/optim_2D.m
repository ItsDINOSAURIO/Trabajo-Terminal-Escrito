clc, clear all; close all;
% rng('default');
warning('off','all');
% % Implementar la reconstrucción del modelo 2D "silueta" a 3D
n_xlsx = "Resultados_Final.xlsx"; 
if ~isfile(n_xlsx), error('Falta el archivo %s', n_xlsx); end
T_datos = readtable(n_xlsx);
F_radio = scatteredInterpolant(T_datos.Potencia_W, T_datos.Tiempo_min, T_datos.Radio_mm, 'linear', 'nearest');
P_min = min(T_datos.Potencia_W); 
P_max = 100; 
T_min = min(T_datos.Tiempo_min);
T_max = max(T_datos.Tiempo_min);
n_frontera = 800; 
f_inicio = figure('Name', 'Selecciona la Fuente de Datos', ...
    'MenuBar', 'none', 'NumberTitle', 'off', ...
    'Position', [300, 300, 500, 300]);
% Texto explicativo
uicontrol('Parent', f_inicio, 'Style', 'text', ...
    'String', '¿Qué tipo de datos deseas procesar?', ...
    'Units', 'normalized', 'Position', [0.1, 0.7, 0.8, 0.15], ...
    'FontSize', 14, 'FontWeight', 'bold');
% Botón para STL
uicontrol('Parent', f_inicio, 'Style', 'pushbutton', ...
    'String', 'Procesar archivo STL', ...
    'Units', 'normalized', 'Position', [0.1, 0.45, 0.8, 0.15], ...
    'FontSize', 12, 'BackgroundColor', [0.2 0.6 0.8], ...
    'ForegroundColor', 'w', 'FontWeight', 'bold', ...
    'Callback', @(src, event) set_tipo_fuente(f_inicio, 'STL'));
% Botón para Imagen
uicontrol('Parent', f_inicio, 'Style', 'pushbutton', ...
    'String', 'Cargar y segmentar imagen', ...
    'Units', 'normalized', 'Position', [0.1, 0.25, 0.8, 0.15], ...
    'FontSize', 12, 'BackgroundColor', [0.8 0.4 0.2], ...
    'ForegroundColor', 'w', 'FontWeight', 'bold', ...
    'Callback', @(src, event) set_tipo_fuente(f_inicio, 'Imagen'));
% Botón para Ejemplo
uicontrol('Parent', f_inicio, 'Style', 'pushbutton', ...
    'String', 'Usar figura de ejemplo', ...
    'Units', 'normalized', 'Position', [0.1, 0.05, 0.8, 0.15], ...
    'FontSize', 12, 'BackgroundColor', [0.4 0.7 0.4], ...
    'ForegroundColor', 'w', 'FontWeight', 'bold', ...
    'Callback', @(src, event) set_tipo_fuente(f_inicio, 'Ejemplo'));
fprintf('Esperando selección del tipo de fuente...\n');
uiwait(f_inicio);
if isvalid(f_inicio)
    tipo_fuente = get(f_inicio, 'UserData');
    close(f_inicio);
else
    error('Ventana cerrada sin selección.');
end
fprintf('Fuente seleccionada: %s\n', tipo_fuente);
switch tipo_fuente
    case 'STL'
        f_sel = figure('Name', 'Selecciona el Plano de Trabajo (STL)', ...
            'MenuBar', 'none', 'NumberTitle', 'off');
        ruta_stl_Recons = "D:\Upiita\8vo\TT1\PRIMER TOMOGRAFÍA_PIERNA_COMPLETA\tumor.stl";
        if ~isfile(ruta_stl_Recons)
            [file, path] = uigetfile('*.stl', 'Selecciona STL');
            if isequal(file,0), error('Cancelado'); end
            ruta_stl_Recons = fullfile(path, file);
        end
        
        [F, V] = stlread_v2(ruta_stl_Recons);
        
        % Plano XY
        pts_xy = unique(V(:, 1:2), 'rows');
        k_xy = convhull(pts_xy(:,1), pts_xy(:,2));
        Front_XY = pts_xy(k_xy, :);
        
        % Plano XZ
        pts_xz = unique([V(:,1), V(:,3)], 'rows');
        k_xz = convhull(pts_xz(:,1), pts_xz(:,2));
        Front_XZ = pts_xz(k_xz, :);
        
        % Plano YZ
        pts_yz = unique([V(:,2), V(:,3)], 'rows');
        k_yz = convhull(pts_yz(:,1), pts_yz(:,2));
        Front_YZ = pts_yz(k_yz, :);
        
        subplot(1,3,1);
        plot(Front_XY(:,1), Front_XY(:,2), 'r-', 'LineWidth', 2);
        title('Opción 1: Plano XY'); axis equal; grid on; xlabel('X'); ylabel('Y');
        
        subplot(1,3,2);
        plot(Front_XZ(:,1), Front_XZ(:,2), 'b-', 'LineWidth', 2);
        title('Opción 2: Plano XZ'); axis equal; grid on; xlabel('X'); ylabel('Z');
        
        subplot(1,3,3);
        plot(Front_YZ(:,1), Front_YZ(:,2), 'g-', 'LineWidth', 2);
        title('Opción 3: Plano YZ'); axis equal; grid on; xlabel('Y'); ylabel('Z');
        
        uicontrol('Parent', f_sel, 'Style', 'pushbutton', 'String', 'Seleccionar XY', ...
            'Units', 'normalized', 'Position', [0.05, 0.05, 0.25, 0.08], ...
            'Callback', @(src, event) set_selection(f_sel, 'Plano XY'));
        
        uicontrol('Parent', f_sel, 'Style', 'pushbutton', 'String', 'Seleccionar XZ', ...
            'Units', 'normalized', 'Position', [0.38, 0.05, 0.25, 0.08], ...
            'Callback', @(src, event) set_selection(f_sel, 'Plano XZ'));
        
        uicontrol('Parent', f_sel, 'Style', 'pushbutton', 'String', 'Seleccionar YZ', ...
            'Units', 'normalized', 'Position', [0.70, 0.05, 0.25, 0.08], ...
            'Callback', @(src, event) set_selection(f_sel, 'Plano YZ'));
        
        fprintf('Por favor, selecciona el plano de trabajo\n');
        uiwait(f_sel);
        
        if isvalid(f_sel)
            opcion = get(f_sel, 'UserData');
            close(f_sel);
        else
            error('Ventana cerrada sin selección.');
        end
        
        switch opcion
            case 'Plano XY', Puntos_Raw = Front_XY; plano_str = 'XY';
            case 'Plano XZ', Puntos_Raw = Front_XZ; plano_str = 'XZ';
            case 'Plano YZ', Puntos_Raw = Front_YZ; plano_str = 'YZ';
            otherwise, error('Operación cancelada.');
        end
        
    case 'Imagen'
        fprintf('Cargando y segmentando imagen...\n');
        [Puntos_Raw, escala_msg, img] = pdi_img();
        if isempty(Puntos_Raw)
            error('Segmentación cancelada o fallida.');
        end
        plano_str = ['IMG (' escala_msg ')'];
        
    case 'Ejemplo'
        fprintf('Usando figura de ejemplo...\n');
        t = linspace(0, 2*pi, n_frontera);
        r = 8 + 1.5*cos(t) + 2.5*sin(2*t) - 1.2*cos(3*t) + 0.5*sin(5*t);
        x_ejemplo = r .* cos(t);
        y_ejemplo = r .* sin(t);
        
        coords_silueta = [x_ejemplo', y_ejemplo'];
        Puntos_Raw = coords_silueta;
        plano_str = 'Ejemplo';
        
    otherwise
        error('Operación cancelada.');
end
fprintf('Optimizando en %s\n', plano_str);
function set_tipo_fuente(figura, valor)
    set(figura, 'UserData', valor);
    uiresume(figura);
end
function set_selection(figura, valor)
    set(figura, 'UserData', valor);
    uiresume(figura);
end
% Interpolación y Suavizado de Frontera
x_raw = Puntos_Raw(:,1); y_raw = Puntos_Raw(:,2);
centroide_original = [mean(x_raw), mean(y_raw)];
dist = [0; cumsum(sqrt(diff(x_raw).^2 + diff(y_raw).^2))];
x_ej = interp1(dist, x_raw, linspace(0, dist(end), n_frontera), 'pchip');
y_ej = interp1(dist, y_raw, linspace(0, dist(end), n_frontera), 'pchip');
% Centrado
x_ej = x_ej - mean(x_ej); y_ej = y_ej - mean(y_ej);
% Fourier (Suavizado rápido)
z = x_ej + 1i * y_ej; fft_vf = fft(z); fft_vf(11:end-10) = 0; 
coords_lim = [real(ifft(fft_vf))', imag(ifft(fft_vf))'];
% coords_lim = [x_raw, y_raw];
fprintf('\nOptimización\n');

n_runs = 30;
global HIST_PSO
n_ant=input('¿Cúantas antenas ocuparás? ');
Resultados = struct();
Res = repmat(struct('N',0,'Radio',0,'Pos',[],'Area',0,'Potencia',0,'Tiempo',0,'Valido',false),1, n_ant);
HIST_PSO = repmat(struct('bestCost',[],'worseCost',[],'bestPos',{{}},'worsePos',  {{}},'swarm',{{}},'iterTime',[]),1, n_ant);
for n = 1:n_ant
    fprintf('Antena: %d\n',n);
    all_costs = cell(n_runs,1);
    all_times = zeros(n_runs,1);
    all_iter_times = cell(n_runs,1);
    RunData = repmat(struct( 'bestCost', [],'bestPos', [], 'iterTime', [], 'solution', [], 'finalCost', []), n_runs,1);
    best_global_cost = inf;
    worse_global_cost = -inf;
    for run = 1:n_runs
        HIST_PSO(n).bestCost = [];
        HIST_PSO(n).worseCost = [];
        HIST_PSO(n).bestPos  = {};
        HIST_PSO(n).worsePos  = {};
        HIST_PSO(n).swarm    = {};
        HIST_PSO(n).iterTime = [];
        t_total = tic; 
        P_ind = P_max / n; 
        n_vars = (2 * n) + 2; 
        x_min = min(coords_lim(:,1)); 
        x_max = max(coords_lim(:,1)); 
        y_min = min(coords_lim(:,2)); 
        y_max = max(coords_lim(:,2)); 
        lim_infe = [repmat([x_min, y_min], 1, n), P_min, T_min]; 
        lim_supe = [repmat([x_max, y_max], 1, n), P_ind, T_max]; 
        fit_fcn = @(p) Fitness(p, n, coords_lim, F_radio); 
        options = optimoptions('particleswarm', ... 
            'Display', 'off', ... 
            'MaxIterations', 70, ... 
            'MaxStallIterations', 50, ... 
            'SwarmSize', 500, ... 
            'SelfAdjustmentWeight', 1.0, ... 
            'SocialAdjustmentWeight', 1.0,... 
            'OutputFcn', @(optimValues,state) ... 
            outfun(optimValues,state,n));
        
        [best_p, min_cost] = particleswarm(fit_fcn, n_vars,lim_infe,lim_supe,options);
        total_time = toc(t_total);
        all_costs{run} = HIST_PSO(n).bestCost;
        all_times(run) = total_time;
        all_iter_times{run} = HIST_PSO(n).iterTime;
        RunData(run).bestCost = HIST_PSO(n).bestCost;
        RunData(run).bestPos  = HIST_PSO(n).bestPos;
        RunData(run).iterTime = HIST_PSO(n).iterTime;
        RunData(run).solution = best_p;
        RunData(run).finalCost = min_cost;
        if min_cost < best_global_cost
            best_global_cost = min_cost;
            best_global_solution = best_p;
            Resultados(n).bestHistory = HIST_PSO(n);
            Resultados(n).bestRun = run;
        end
        if min_cost > worse_global_cost
            worse_global_cost = min_cost;
            worse_global_solution = best_p;
            Resultados(n).worstHistory = HIST_PSO(n);
            Resultados(n).worstRun = run;
        end
        fprintf('%d/%d\n',run,n_runs);
    end
    Resultados(n).Runs = RunData;
    Resultados(n).costs = all_costs;
    Resultados(n).times = all_times;
    Resultados(n).iterTimes = all_iter_times;
    Resultados(n).bestSolution = best_global_solution;
    Resultados(n).worseSolution = worse_global_solution;
    max_iter = 0;
    for r = 1:n_runs
        max_iter = max(max_iter,length(Resultados(n).costs{r}));
    end
    conv_matrix = NaN(n_runs, max_iter);
    for r = 1:n_runs
        temp = Resultados(n).costs{r};
        conv_matrix(r,1:length(temp)) = temp;
    
    end
    mean_conv = mean(conv_matrix, 1, 'omitnan');
    std_conv = std(conv_matrix, 0, 1, 'omitnan');
    Resultados(n).conv_matrix = conv_matrix;
    Resultados(n).mean_conv = mean(conv_matrix,1,'omitnan');
    Resultados(n).std_conv = std(conv_matrix,0,1,'omitnan');
end
for n = 1:n_ant
    max_iter = 0;
    for r = 1:n_runs
        max_iter = max(max_iter, ...
            length(Resultados(n).costs{r}));
    end
    conv_matrix = NaN(n_runs, max_iter);
    for r = 1:n_runs
        temp = Resultados(n).costs{r};
        conv_matrix(r,1:length(temp)) = temp;
    end
    mean_conv = mean(conv_matrix, 1, 'omitnan');
    std_conv  = std(conv_matrix, 0, 1, 'omitnan');
    Resultados(n).mean_conv = mean_conv;
    Resultados(n).std_conv  = std_conv;
    Resultados(n).conv_matrix = conv_matrix;
    figure;
    x = 1:length(mean_conv);
    hold on;
    plot(x, mean_conv, 'LineWidth', 2,'DisplayName', 'Fitness promedio');


    plot(x, mean_conv + std_conv, '--','DisplayName', '+1 standard deviation');
    plot(x, mean_conv - std_conv, '--', 'DisplayName', '-1 standard deviation');
    xlabel('Iteration');
    ylabel('Fitness Average Value');
    title(sprintf('Average Convergence - %d antennas', n));
    legend('Location','best');
    grid on;
end
figure('Name', 'Convergence Comparisson','Units','normalized')
hold on;
for n = 1:n_ant
    max_iter = 0;
    for r = 1:n_runs
        max_iter = max(max_iter,length(Resultados(n).costs{r}));
    end
    conv_matrix = NaN(n_runs, max_iter);
    for r = 1:n_runs
        temp = Resultados(n).costs{r};
        conv_matrix(r,1:length(temp)) = temp;
    end
    mean_conv = mean(conv_matrix, 1, 'omitnan');
    plot(mean_conv, 'LineWidth', 2);
end
xlabel('Iteration');
ylabel('Fitness Value');
title('Convergence Comparisson');
legend(arrayfun(@(k) sprintf('%d Antennas',k),1:n_ant,'UniformOutput', false));
grid on;
figure;
mean_times = zeros(1,n_ant);
std_times = zeros(1,n_ant);
for n = 1:n_ant
    mean_times(n) = mean(Resultados(n).times);
    std_times(n) = std(Resultados(n).times);
end
bar(1:n_ant, mean_times);
hold on;
errorbar(1:n_ant, mean_times, std_times, '.');
xlabel('Number of antennas');
ylabel('Time [s]');
title('Average Time of Optimization');
grid on;
figure;
hold on;
for n = 1:n_ant
    iter_mean = [];
    max_iter = 0;
    for r = 1:n_runs
        max_iter = max(max_iter,length(Resultados(n).iterTimes{r}));
    end
    iter_matrix = NaN(n_runs, max_iter);
    for r = 1:n_runs
        temp = Resultados(n).iterTimes{r};
        iter_matrix(r,1:length(temp)) = temp;
    end
    iter_mean = mean(iter_matrix, 1, 'omitnan');
    plot(iter_mean, 'LineWidth', 2);
end
xlabel('Iteration');
ylabel('Time [s]');
title('Average Time per Iteration');
legend(arrayfun(@(k) sprintf('%d Antennas',k),1:n_ant,'UniformOutput', false));
grid on;
areas_finales = zeros(1,n_ant);
for i = 1:n_ant
    best_p = Resultados(i).bestSolution;
    if ~isempty(best_p)
        P_opt = round(best_p(end-1)/5)*5;
        T_opt = best_p(end);
        r_res = F_radio(P_opt, T_opt);
        areas_finales(i) = i * pi * r_res^2;
    end
end
[max_area, idx_ganador] = max(areas_finales);
for k=1:2
    for n = 1:n_ant
        figure('Name',sprintf('X value Coordinate Convergence - %d antennas',n));
        hold on;
        if k==1
            bestPosHist = Resultados(n).worstHistory.bestPos;
            title(sprintf('X value Convergence - Worst case (%d antennas)',n));
        else
            bestPosHist = Resultados(n).bestHistory.bestPos;
            title(sprintf('X value Convergence - Best case (%d antennas)',n));
        end
        for ant = 1:n
            idx_x = (ant-1)*2 + 1;
            x_hist = cellfun(@(v) v(idx_x), bestPosHist);
            plot(x_hist,'LineWidth',2,'DisplayName',sprintf('Antena %d',ant));
        end
        xlabel('Iteration');
        ylabel('X centroid value [mm]');
        legend;
        grid on;
    end
end


for k=1:2
    for n = 1:n_ant
        figure('Name',sprintf('Y value Coordinate Convergence - %d antennas',n));
        hold on;
        if k==1
            bestPosHist = Resultados(n).worstHistory.bestPos;
            title(sprintf('Y value Convergence - Worst case (%d antennas)',n));
        else
            bestPosHist = Resultados(n).bestHistory.bestPos;
            title(sprintf('Y value Convergence - Best case (%d antennas)',n));
        end
        for ant = 1:n
            idx_y = (ant-1)*2 + 1;
            y_hist = cellfun(@(v) v(idx_y), bestPosHist);
            plot(y_hist,'LineWidth',2,'DisplayName',sprintf('Antena %d',ant));
        end
        xlabel('Iteration');
        ylabel('Y centroid value [mm]');
        % title(sprintf('X value Convergence - Worst case (%d antennas)',n));
        legend;
        grid on;
    end
end

figure('Name', 'Optimización Potencia-Tiempo', 'Units', 'normalized');
for i = 1:n_ant
    p_cols = ceil(sqrt(n_ant));      
    p_rows = ceil(n_ant / p_cols);
    subplot(p_rows, p_cols, i);
    if strcmp(tipo_fuente, 'Imagen')
        u_centroide = true;
        imshow(img.Image, img.Ref);
        set(gca,'YDir','reverse');
        hold on;
        
        axis equal
        axis tight
        xlim(img.Ref.XWorldLimits)
        ylim(img.Ref.YWorldLimits)
        coords_lim_img = coords_lim + centroide_original;
        plot(coords_lim_img(:,1), coords_lim_img(:,2), 'w-', 'LineWidth', 2.5); 
    else
        u_centroide = false;
        plot(coords_lim(:,1), coords_lim(:,2), 'w-', 'LineWidth', 2.5); hold on;
    end
  
    best_p = Resultados(i).bestSolution;
    if isempty(best_p)
        continue;
    end
    
    P_opt = round(best_p(end-1)/5)*5;
    T_opt = best_p(end);
    pos_res = reshape(best_p(1:end-2), 2, [])';
    r_res = F_radio(P_opt, T_opt);
    area_res = i * pi * r_res^2;
    Res(i).N = i;
    Res(i).Radio = r_res;
    Res(i).Pos = pos_res;
    Res(i).Area = area_res;
    Res(i).Potencia = P_opt;
    Res(i).Tiempo = T_opt;
    Res(i).Valido = true;
    if Res(i).Valido && Res(i).Area > 0
        th = 0:pi/50:2*pi;
        x_c = Res(i).Radio * cos(th);
        y_c = Res(i).Radio * sin(th);
        colores = lines(i);
        
        for k = 1:i
            if u_centroide
                cx = Res(i).Pos(k,1) + centroide_original(1); 
                cy = Res(i).Pos(k,2) + centroide_original(2);
            else 
                cx = Res(i).Pos(k,1);
                cy = Res(i).Pos(k,2);
            end
        
            fill(cx + x_c, cy + y_c, colores(k,:),'FaceAlpha', 0.5,'EdgeColor', 'w','LineWidth', 1.5);
        
            plot(cx, cy, '+','MarkerSize', 14,'MarkerFaceColor', 'y','LineWidth', 2);
        
            txt = sprintf('A%d\nX = %.1f mm\nY = %.1f mm', k, cx,cy);
        
            text(cx + 0.5, cy + 0.5, txt,'FontSize', 9,'FontWeight', 'bold','Color', 'k','BackgroundColor', [1 1 1 0.7],'Margin', 2);
        end
        
        titulo_ant = sprintf('%d Antennas\nP: %.1fW | T: %.1f min\nRadius: %.1f mm | Area: %.2f mm²', ...
                            i, Res(i).Potencia, Res(i).Tiempo, Res(i).Radio, Res(i).Area);
        if i == idx_ganador
            title(['Óptimo' newline titulo_ant], 'FontWeight', 'bold');
        else
            title(titulo_ant);
        end
    else
        if strcmp(tipo_fuente,'Imagen')
            text(mean(img.Ref.XWorldLimits), mean(img.Ref.YWorldLimits), ...
                 'Configuración Inviable', 'HorizontalAlignment', 'center', ...
                 'FontSize', 12, 'Color', 'r', 'FontWeight', 'bold', 'BackgroundColor', [1 1 1 0.7]);
        else
            text(mean(coords_lim(:,1)), mean(coords_lim(:,2)), ...
                 'Configuración Inviable', 'HorizontalAlignment', 'center', ...
                 'FontSize', 12, 'Color', 'r', 'FontWeight', 'bold', 'BackgroundColor', [1 1 1 0.7]);
        end
        title(sprintf('%d Antennas - Not applicable', i), 'Color', 'r');
    end
    
    axis equal; axis on; grid on; box on;
end
sgtitle(['Best Optimization case of Ablation per Radii on (' plano_str ') plane'], 'FontSize', 16);
figure('Name', 'Worst Power vs Time Optimization', 'Units', 'normalized');
for i = 1:n_ant
    p_cols = ceil(sqrt(n_ant));      
    p_rows = ceil(n_ant / p_cols);
    subplot(p_rows, p_cols, i);
    if strcmp(tipo_fuente, 'Imagen')
        u_centroide = true;
        imshow(img.Image, img.Ref);
        set(gca,'YDir','reverse');
        hold on;
        
        axis equal
        axis tight
        xlim(img.Ref.XWorldLimits)
        ylim(img.Ref.YWorldLimits)
        coords_lim_img = coords_lim + centroide_original;
        plot(coords_lim_img(:,1), coords_lim_img(:,2), 'w-', 'LineWidth', 2.5); 
    else
        u_centroide = false;
        plot(coords_lim(:,1), coords_lim(:,2), 'w-', 'LineWidth', 2.5); hold on;
    end
  
    best_p = Resultados(i).worseSolution;
    if isempty(best_p)
        continue;
    end
    
    P_opt = round(best_p(end-1)/5)*5;
    T_opt = best_p(end);
    
    pos_res = reshape(best_p(1:end-2), 2, [])';
    
    r_res = F_radio(P_opt, T_opt);
    
    area_res = i * pi * r_res^2;
    
    Res(i).N = i;
    Res(i).Radio = r_res;
    Res(i).Pos = pos_res;
    Res(i).Area = area_res;
    Res(i).Potencia = P_opt;
    Res(i).Tiempo = T_opt;
    Res(i).Valido = true;
    if Res(i).Valido && Res(i).Area > 0
        th = 0:pi/50:2*pi;
        x_c = Res(i).Radio * cos(th);
        y_c = Res(i).Radio * sin(th);
        colores = lines(i);
        
        for k = 1:i
            if u_centroide
                cx = Res(i).Pos(k,1) + centroide_original(1); 
                cy = Res(i).Pos(k,2) + centroide_original(2);
            else 
                cx = Res(i).Pos(k,1);
                cy = Res(i).Pos(k,2);
            end
        
            fill(cx + x_c, cy + y_c, colores(k,:),'FaceAlpha', 0.5,'EdgeColor', 'w','LineWidth', 1.5);
        
            plot(cx, cy, '+','MarkerSize', 14,'MarkerFaceColor', 'y','LineWidth', 2);
        
            txt = sprintf('A%d\nX = %.1f mm\nY = %.1f mm', k, cx,cy);
        
            text(cx + 0.5, cy + 0.5, txt,'FontSize', 9,'FontWeight', 'bold','Color', 'k','BackgroundColor', [1 1 1 0.7],'Margin', 2);
        end
        
        titulo_ant = sprintf('%d Antennas\nP: %.1fW | T: %.1f min\nRadius: %.1f mm | Area: %.2f mm²', ...
                            i, Res(i).Potencia, Res(i).Tiempo, Res(i).Radio, Res(i).Area);
        title(['Peor caso' newline titulo_ant], 'Color', 'r');
    else
        if strcmp(tipo_fuente,'Imagen')
            text(mean(img.Ref.XWorldLimits), mean(img.Ref.YWorldLimits), ...
                 'Configuración Inviable', 'HorizontalAlignment', 'center', ...
                 'FontSize', 12, 'Color', 'r', 'FontWeight', 'bold', 'BackgroundColor', [1 1 1 0.7]);
        else
            text(mean(coords_lim(:,1)), mean(coords_lim(:,2)), ...
                 'Configuración Inviable', 'HorizontalAlignment', 'center', ...
                 'FontSize', 12, 'Color', 'r', 'FontWeight', 'bold', 'BackgroundColor', [1 1 1 0.7]);
        end
        title(sprintf('%d Antenas - Not applicable', i), 'Color', 'r');
    end
    
    axis equal; axis on; grid on; box on;
end
sgtitle(['Worst Optimization case per Radii on the (' plano_str ') plane'], 'FontSize', 16);


fprintf('\n');
opcion_guardar = input('¿Deseas guardar las figuras generadas en formato .fig? (s/n): ', 's');
if strcmpi(opcion_guardar, 's')
    fecha_hora = datestr(now, 'yyyy-mm-dd_HH-MM-SS');
    carpeta_destino = fullfile(pwd, ['Simulacion_', fecha_hora]);
    
    mkdir(carpeta_destino);
    fprintf('Guardando figuras en: %s\n', carpeta_destino);
    
    figs_abiertas = findobj('Type', 'figure');
    for i_fig = 1:length(figs_abiertas)
        fig_actual = figs_abiertas(i_fig);
        nombre_fig = fig_actual.Name;
        if isempty(nombre_fig)
            nombre_fig = sprintf('Figura_%d', fig_actual.Number);
        end
        nombre_fig = regexprep(nombre_fig, '[<>:"/\\|?*]', '_');
        ruta_fig = fullfile(carpeta_destino, [nombre_fig '.fig']);
        savefig(fig_actual, ruta_fig);
    end
    fprintf('¡Figuras guardadas exitosamente!\n');
else
    fprintf('Operación de guardado omitida.\n');
end

% =========================================================================

function [silueta_mm, escala, img_mm] = pdi_img()
    silueta_mm = []; escala = ''; img_mm=[];
    
    [file, path] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', 'Imágenes'}, 'Seleccionar Imagen Médica');
    if isequal(file, 0), return; end
    img = imread(fullfile(path, file));
    f_c = figure('Name', 'RECORTAR ROI', 'NumberTitle','off');
    imshow(img); title('Recorta el tumor (Doble clic)', 'FontSize', 14);
    BW = roipoly;
    B = bwboundaries(BW);
    contorno = B{1};
    close(f_c);
    if isempty(B), error('No se detectó contorno.'); end
    
    b_pixels = [B{1}(:,2), B{1}(:,1)]; 
    
    mm_real = inputdlg({'Ingrese el ancho en mm de la imagen:'}, 'Calibración Física', [1 50], {'50'});
    
    if isempty(mm_real)
        mm_real = 50; 
    else
        mm_real = str2double(mm_real{1});
    end
    
    if isnan(mm_real) || mm_real <= 0
        mm_real = 50; 
    end
    
    ancho_pix = size(img, 2);
    mm_por_pixel = mm_real / ancho_pix;
    
    silueta_mm = b_pixels * mm_por_pixel;
    h = size(img,1);
    w = size(img,2);
    R = imref2d([h w], [0, w * mm_por_pixel], [0, h * mm_por_pixel]);
    
    img_mm = struct;
    img_mm.Image = img;
    img_mm.Ref = R;
    
    escala = sprintf('Escala: %.2f px/mm', 1/mm_por_pixel);
    
    figure('Name', 'Contorno Detectado', 'NumberTitle','off');
    imshow(img); hold on;
    plot(contorno(:,2), contorno(:,1), 'r', 'LineWidth', 2);
    title(['Contorno detectado (' num2str(mm_real) ' mm ancho)']);
end
function costo = Fitness(particula, n_antenas, poligono, F_radio)
    coords_vec = particula(1:end-2); 
    P_val = particula(end-1);
    T_val = particula(end);
    
    radio = F_radio(P_val, T_val);
    
    if radio < 1.0 
        costo = 1e6; return; 
    end
    
    coords = reshape(coords_vec, 2, [])';
    
    area_total = n_antenas * pi * radio^2;
    w_potencia = 5.0; 
    w_tiempo = 5.0;  
    
    costo_base = -area_total + (w_potencia * P_val) + (w_tiempo * T_val);
    penalizacion = 0;
    
    if n_antenas > 1
        dist_centros = pdist(coords);
        limite_distancia = 2.0 * radio;
        violaciones = dist_centros < limite_distancia;
        if any(violaciones)
            diffs = limite_distancia - dist_centros(violaciones);
            penalizacion = penalizacion + sum(diffs.^2) * 1e6; 
        end
    end
    
    [in, ~] = inpolygon(coords(:,1), coords(:,2), poligono(:,1), poligono(:,2));
    %Centro Fuera del Tumor
    if any(~in)
        penalizacion = penalizacion + sum(~in) * 1e6;
    end
    
    %Círculo Saliendo del Tumor
    if any(in)
        coords_in = coords(in, :);
        dists_borde = pdist2(coords_in, poligono, 'euclidean', 'Smallest', 1);
        
        viola_borde = dists_borde < radio;
        if any(viola_borde)
            diffs_b = radio - dists_borde(viola_borde);
            penalizacion = penalizacion + sum(diffs_b.^2) * 1e6;
        end
    end
    
    costo = costo_base + penalizacion;
end
function [F, V] = stlread_v2(filename)
    fid = fopen(filename,'r');
    if fid == -1, error('Error file'); end
    firstLine = fgetl(fid); fclose(fid);
    if contains(lower(firstLine), 'solid')
        [F,V] = stlread(filename); return; 
    end
    fid = fopen(filename,'r'); fseek(fid,80, 'bof'); 
    numFaces = fread(fid, 1, 'uint32');
    F = zeros(numFaces,3); V = zeros(numFaces*3,3);
    for i = 1:numFaces
        fread(fid,3,'float32'); 
        dat = fread(fid,9,'float32'); 
        fread(fid,1,'uint16'); 
        idx = (i-1)*3 + 1;
        V(idx:idx+2,:) = reshape(dat,3,3)';
        F(i,:) = idx:idx+2;
    end
    fclose(fid);
end
function stop = outfun(optimValues,state,n)
    global HIST_PSO
    persistent t_iter
    stop = false;
    switch state
        case 'init'
            t_iter = tic;
        case 'iter'
            HIST_PSO(n).bestCost(end+1) = optimValues.bestfval;
            HIST_PSO(n).bestPos{end+1} = optimValues.bestx;
            HIST_PSO(n).swarm{end+1} = optimValues.swarm;
            HIST_PSO(n).iterTime(end+1) = toc(t_iter);
            t_iter = tic;
    end
end