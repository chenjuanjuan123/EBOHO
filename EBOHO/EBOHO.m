function [Best_score, Best_pos, HO_curve] = EBOHO( ...
    SearchAgents, Max_iterations, lowerbound, upperbound, dimension, fitness)
% EBOHO: Enhanced Hippopotamus Optimization Algorithm (Improved Version)
%        The improvement strategies include:
%        1) Using Beta function to initialize the population
%        2) Introducing the Elite-Mean Operator to enhance search coverage and accelerate convergence
%        3) Using Lens Imaging Reverse Learning to generate reverse candidate solutions
%
% Input Parameters:
%   SearchAgents    - Number of search agents (population size)
%   Max_iterations  - Maximum number of iterations
%   lowerbound      - Lower bound of the variables (scalar or vector matching the dimension)
%   upperbound      - Upper bound of the variables (scalar or vector matching the dimension)
%   dimension       - Problem dimension
%   fitness         - Objective function (as a function handle)
%
% Output Parameters:
%   Best_score      - Global best fitness (objective function value)
%   Best_pos        - Global best solution (position vector)
%   HO_curve        - Global best fitness recorded during each iteration (convergence curve)

    %% Step 0: Extend lower and upper bounds to each dimension
    if numel(lowerbound) == 1
        lowerbound = ones(1, dimension) .* lowerbound;
    end
    if numel(upperbound) == 1
        upperbound = ones(1, dimension) .* upperbound;
    end

    %% Step 1: Use Beta function to initialize the population
    a = 0.8;  % Beta distribution parameter
    b = 0.8;  % Beta distribution parameter
    X = zeros(SearchAgents, dimension);  % Population position matrix
    fit = zeros(1, SearchAgents);         % Individual fitness

    for d = 1:dimension
        for agent = 1:SearchAgents
            k = betarnd(a, b);  % Generate position using Beta distribution random numbers
            X(agent, d) = lowerbound(d) + (upperbound(d) - lowerbound(d)) * k;
        end
    end

    for i = 1:SearchAgents
        fit(i) = fitness(X(i, :));
    end

    %% Step 2: Initialize the global best solution
    [fbest, location] = min(fit);
    Xbest = X(location, :);
    best_so_far = zeros(1, Max_iterations);

    %% Step 3: Main loop
    for t = 1:Max_iterations
        % Update global best solution
        [current_best, location] = min(fit);
        if current_best < fbest
            fbest = current_best;
            Xbest = X(location, :);
        end

        %% Phase 1: Hippos update in the river or pond (exploration phase)
        for i = 1:SearchAgents/2
            Dominant_hippopotamus = Xbest;
            I1 = randi([1,2],1,1);
            I2 = randi([1,2],1,1);
            Ip1 = randi([0,1],1,2);
            RandGroupNumber = randperm(SearchAgents,1);
            RandGroup = randperm(SearchAgents, RandGroupNumber);
            if length(RandGroup) == 1
                MeanGroup = X(RandGroup(1), :);
            else
                MeanGroup = mean(X(RandGroup, :), 1);
            end

            Alfa{1} = (I2 * rand(1, dimension) + (~Ip1(1)));
            Alfa{2} = 2 * rand(1, dimension) - 1;
            Alfa{3} = rand(1, dimension);
            Alfa{4} = (I1 * rand(1, dimension) + (~Ip1(2)));
            Alfa{5} = rand;
            A = Alfa{randi([1,5],1,1)};
            B = Alfa{randi([1,5],1,1)};

            X_P1(i,:) = X(i,:) + rand(1,1) .* (Dominant_hippopotamus - I1 .* X(i,:));
            T_scale = exp(-t / Max_iterations);
            if T_scale > 0.6
                X_P2(i,:) = X(i,:) + A .* (Dominant_hippopotamus - I2 .* MeanGroup);
            else
                if rand > 0.5
                    X_P2(i,:) = X(i,:) + B .* (MeanGroup - Dominant_hippopotamus);
                else
                    X_P2(i,:) = lowerbound + (upperbound - lowerbound) .* rand(1, dimension);
                end
            end

            X_P2(i,:) = min(max(X_P2(i,:), lowerbound), upperbound);

            F_P1(i) = fitness(X_P1(i,:));
            if F_P1(i) < fit(i)
                X(i,:) = X_P1(i,:);
                fit(i) = F_P1(i);
            end

            F_P2(i) = fitness(X_P2(i,:));
            if F_P2(i) < fit(i)
                X(i,:) = X_P2(i,:);
                fit(i) = F_P2(i);
            end
        end

        %% Phase 2: Hippos defend against predators (exploration phase)
        for i = (SearchAgents/2 + 1) : SearchAgents
            predator = lowerbound + rand(1, dimension) .* (upperbound - lowerbound);
            F_HL = fitness(predator);
            distance2Leader = abs(predator - X(i,:));
            b = unifrnd(2,4);
            c = unifrnd(1,1.5);
            d = unifrnd(2,3);
            l = unifrnd(-2*pi,2*pi);
            RL = 0.05 * levy(SearchAgents, dimension, 1.5);

            if fit(i) > F_HL
                X_P3(i,:) = RL(i,:) .* predator + (b / (c - d*cos(l))) .* (1 ./ distance2Leader);
            else
                X_P3(i,:) = RL(i,:) .* predator + (b / (c - d*cos(l))) .* (1 ./ (2 * distance2Leader + rand(1, dimension)));
            end
            X_P3(i,:) = min(max(X_P3(i,:), lowerbound), upperbound);
            F_P3(i) = fitness(X_P3(i,:));
            if F_P3(i) < fit(i)
                X(i,:) = X_P3(i,:);
                fit(i) = F_P3(i);
            end
        end

        %% Phase 3: Hippos escape from predators (exploitation phase)
        for i = 1:SearchAgents
            LO_LOCAL = lowerbound ./ t;
            HI_LOCAL = upperbound ./ t;
            Alfa{1} = 2 * rand(1, dimension) - 1;
            Alfa{2} = rand(1, 1);
            Alfa{3} = randn;
            D = Alfa{randi([1,3],1,1)};
            X_P4(i,:) = X(i,:) + rand(1,1) .* (LO_LOCAL + D .* (HI_LOCAL - LO_LOCAL));
            X_P4(i,:) = min(max(X_P4(i,:), lowerbound), upperbound);
            F_P4(i) = fitness(X_P4(i,:));
            if F_P4(i) < fit(i)
                X(i,:) = X_P4(i,:);
                fit(i) = F_P4(i);
            end
        end

        %% Phase 4: Elite-Mean Operator (enhancing search coverage & accelerating convergence)
        MeanPos = mean(X, 1);
        EliteMeanPoint = 0.7 * Xbest + 0.3 * MeanPos;
        for i = 1:SearchAgents
            r = rand(1, dimension);
            X_EM(i,:) = X(i,:) + r .* (EliteMeanPoint - X(i,:));
            X_EM(i,:) = min(max(X_EM(i,:), lowerbound), upperbound);
            F_EM(i) = fitness(X_EM(i,:));
            if F_EM(i) < fit(i)
                X(i,:) = X_EM(i,:);
                fit(i) = F_EM(i);
            end
        end

        %% Phase 5: Lens Imaging Reverse Learning
        % Calculate the center of the search space
        center = (lowerbound + upperbound) / 2;
        % Adjust γ parameter dynamically: larger in early stages to expand the search, gradually approach 1
        gamma = 1 + ((Max_iterations - t) / Max_iterations) * rand;  
        for i = 1:SearchAgents
            X_lens(i,:) = center + gamma .* (center - X(i,:));
            X_lens(i,:) = min(max(X_lens(i,:), lowerbound), upperbound);
            F_lens(i) = fitness(X_lens(i,:));
            if F_lens(i) < fit(i)
                X(i,:) = X_lens(i,:);
                fit(i) = F_lens(i);
            end
        end

        % Update the global best solution
        [current_best, location] = min(fit);
        if current_best < fbest
            fbest = current_best;
            Xbest = X(location, :);
        end

        best_so_far(t) = fbest;
        disp(['Iteration ' num2str(t) ': Best Cost = ' num2str(best_so_far(t))]);
    end

    %% Step 4: Output final results
    Best_score = fbest;       % Global best fitness
    Best_pos   = Xbest;       % Global best solution vector
    HO_curve   = best_so_far; % Convergence curve
end

%% ====== Auxiliary function: Levy step generation (Mantegna's algorithm) ======
function L = levy(N, dim, beta)
    sigma = ( gamma(1 + beta) * sin(pi*beta/2) / ...
             ( gamma((1 + beta) / 2) * beta * 2^((beta - 1)/2) ) )^(1 / beta);
    u = randn(N, dim) * sigma;
    v = randn(N, dim);
    L = u ./ abs(v).^(1 / beta);
end
