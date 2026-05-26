clc;
clear;

g = 9.81;

disp('====================================');
disp(' PIPING AND PUMP DESIGN CALCULATOR ');
disp('====================================');
disp('1. Determine Pipe Diameter');
disp('2. Determine Pump Requirement');
disp('3. Exit');

choice = input('Enter your choice: ');

if choice == 1

    clc;
    disp('====================================');
    disp(' PIPE DIAMETER DESIGN USING BERNOULLI ');
    disp('====================================');

    Q = input('Enter flow rate, Q (m^3/s): ');
    L = input('Enter pipe length, L (m): ');
    rho = input('Enter fluid density, rho (kg/m^3): ');
    mu = input('Enter dynamic viscosity, mu (Pa.s): ');

    disp(' ');
    disp('Choose your own datum/reference level.');
    datum = input('Enter datum description: ', 's');

    disp(' ');
    disp('--- Point 1 Information ---');
    P1 = input('Enter pressure at Point 1, P1 (Pa): ');
    V1 = input('Enter velocity at Point 1, V1 (m/s): ');
    z1 = input('Enter elevation of Point 1 from datum, z1 (m): ');

    disp(' ');
    disp('--- Point 2 Information ---');
    P2 = input('Enter pressure at Point 2, P2 (Pa): ');
    V2 = input('Enter velocity at Point 2, V2 (m/s): ');
    z2 = input('Enter elevation of Point 2 from datum, z2 (m): ');

    pressure_head = (P1 - P2) / (rho * g);
    velocity_head = (V1^2 - V2^2) / (2 * g);
    elevation_head = z1 - z2;
    h_available = pressure_head + velocity_head + elevation_head;

    if h_available <= 0
        error('Available head is zero or negative. Flow cannot occur without a pump.');
    end

    disp(' ');
    disp('Select pipe material:');
    disp('1. PVC / Plastic');
    disp('2. Commercial Steel');
    disp('3. Galvanized Iron');
    disp('4. Cast Iron');
    disp('5. Concrete');
    disp('6. Copper / Brass');
    disp('7. Custom roughness');

    matChoice = input('Enter material choice: ');

    switch matChoice
        case 1
            material = 'PVC / Plastic';
            epsilon = 0.0000015;
        case 2
            material = 'Commercial Steel';
            epsilon = 0.000045;
        case 3
            material = 'Galvanized Iron';
            epsilon = 0.00015;
        case 4
            material = 'Cast Iron';
            epsilon = 0.00026;
        case 5
            material = 'Concrete';
            epsilon = 0.00030;
        case 6
            material = 'Copper / Brass';
            epsilon = 0.0000015;
        case 7
            material = 'Custom';
            epsilon = input('Enter roughness value, epsilon (m): ');
        otherwise
            error('Invalid material choice.');
    end

    K_total = 0;

    disp(' ');
    disp('Minor loss fittings/valves:');
    disp('1. 90 degree standard bend       K = 0.90');
    disp('2. 45 degree bend                K = 0.40');
    disp('3. Gate valve fully open         K = 0.15');
    disp('4. Globe valve fully open        K = 10.00');
    disp('5. Tee junction                  K = 1.80');
    disp('6. Sharp entrance                K = 0.50');
    disp('7. Pipe exit                     K = 1.00');
    disp('8. Sudden contraction            K = 0.42');
    disp('9. Sudden expansion              K = 1.00');
    disp('0. Finish adding fittings');

    while true
        fitChoice = input('Select fitting type, or 0 to finish: ');

        if fitChoice == 0
            break;
        end

        quantity = input('Enter quantity of this fitting: ');

        switch fitChoice
            case 1
                K = 0.90;
            case 2
                K = 0.40;
            case 3
                K = 0.15;
            case 4
                K = 10.00;
            case 5
                K = 1.80;
            case 6
                K = 0.50;
            case 7
                K = 1.00;
            case 8
                K = 0.42;
            case 9
                K = 1.00;
            otherwise
                disp('Invalid fitting choice. Try again.');
                continue;
        end

        K_total = K_total + quantity * K;
    end

    D_low = 0.001;
    D_high = 5.0;
    tolerance = 0.000001;
    maxIter = 1000;

    for i = 1:maxIter

        D = (D_low + D_high) / 2;

        A = pi * D^2 / 4;
        V_pipe = Q / A;
        Re = rho * V_pipe * D / mu;

        if Re < 2300
            f = 64 / Re;
            regime = 'Laminar';
        else
            f = 0.25 / (log10((epsilon / (3.7 * D)) + (5.74 / Re^0.9)))^2;
            regime = 'Turbulent';
        end

        h_major = f * (L / D) * (V_pipe^2 / (2 * g));
        h_minor = K_total * (V_pipe^2 / (2 * g));
        h_pipe = h_major + h_minor;

        if abs(h_pipe - h_available) < tolerance
            break;
        end

        if h_pipe > h_available
            D_low = D;
        else
            D_high = D;
        end

    end

    deltaP = P1 - P2;

    disp(' ');
    disp('====================================');
    disp(' RESULTS ');
    disp('====================================');

    fprintf('Datum selected: %s\n', datum);

    fprintf('\n--- Bernoulli Head Terms ---\n');
    fprintf('Pressure head difference = %.4f m\n', pressure_head);
    fprintf('Velocity head difference = %.4f m\n', velocity_head);
    fprintf('Elevation head difference = %.4f m\n', elevation_head);
    fprintf('Available head for pipe losses = %.4f m\n', h_available);

    fprintf('\n--- Pressure Information ---\n');
    fprintf('P1 = %.2f Pa\n', P1);
    fprintf('P2 = %.2f Pa\n', P2);
    fprintf('Pressure drop, P1 - P2 = %.2f Pa\n', deltaP);
    fprintf('Pressure drop, P1 - P2 = %.2f kPa\n', deltaP / 1000);

    fprintf('\n--- Pipe and Loss Results ---\n');
    fprintf('Selected material: %s\n', material);
    fprintf('Pipe roughness, epsilon = %.8f m\n', epsilon);
    fprintf('Total minor loss coefficient, K_total = %.3f\n', K_total);
    fprintf('Required pipe diameter, D = %.6f m\n', D);
    fprintf('Required pipe diameter, D = %.2f mm\n', D * 1000);
    fprintf('Pipe area, A = %.6f m^2\n', A);
    fprintf('Pipe velocity, V = %.3f m/s\n', V_pipe);
    fprintf('Reynolds number, Re = %.2f\n', Re);
    fprintf('Flow regime: %s\n', regime);
    fprintf('Friction factor, f = %.5f\n', f);
    fprintf('Major head loss = %.4f m\n', h_major);
    fprintf('Minor head loss = %.4f m\n', h_minor);
    fprintf('Total pipe head loss = %.4f m\n', h_pipe);
    fprintf('Iterations used = %d\n', i);

elseif choice == 2

    clc;
    disp('====================================');
    disp(' PUMP REQUIREMENT DESIGN ');
    disp('====================================');

    disp('Pump calculation method:');
    disp('1. Calculate pump head using known pipe diameter');
    disp('2. Calculate pump head using given total head loss');

    pumpChoice = input('Enter your choice: ');

    rho = input('Enter fluid density, rho (kg/m^3): ');
    Q = input('Enter flow rate, Q (m^3/s): ');

    disp(' ');
    disp('Choose your own datum/reference level.');
    datum = input('Enter datum description: ', 's');

    disp(' ');
    disp('--- Point 1 / Suction Side Information ---');
    P1 = input('Enter pressure at Point 1, P1 (Pa): ');
    V1 = input('Enter velocity at Point 1, V1 (m/s): ');
    z1 = input('Enter elevation of Point 1 from datum, z1 (m): ');

    disp(' ');
    disp('--- Point 2 / Discharge Side Information ---');
    P2 = input('Enter pressure at Point 2, P2 (Pa): ');
    V2 = input('Enter velocity at Point 2, V2 (m/s): ');
    z2 = input('Enter elevation of Point 2 from datum, z2 (m): ');

    eta = input('Enter pump efficiency as decimal, example 0.75: ');

    pressure_head = (P2 - P1) / (rho * g);
    velocity_head = (V2^2 - V1^2) / (2 * g);
    elevation_head = z2 - z1;

    if pumpChoice == 1

        disp(' ');
        disp('--- Pipe Loss Calculation Using Known Diameter ---');

        D = input('Enter pipe diameter, D (m): ');
        L = input('Enter pipe length, L (m): ');
        mu = input('Enter dynamic viscosity, mu (Pa.s): ');

        disp(' ');
        disp('Select pipe material:');
        disp('1. PVC / Plastic');
        disp('2. Commercial Steel');
        disp('3. Galvanized Iron');
        disp('4. Cast Iron');
        disp('5. Concrete');
        disp('6. Copper / Brass');
        disp('7. Custom roughness');

        matChoice = input('Enter material choice: ');

        switch matChoice
            case 1
                material = 'PVC / Plastic';
                epsilon = 0.0000015;
            case 2
                material = 'Commercial Steel';
                epsilon = 0.000045;
            case 3
                material = 'Galvanized Iron';
                epsilon = 0.00015;
            case 4
                material = 'Cast Iron';
                epsilon = 0.00026;
            case 5
                material = 'Concrete';
                epsilon = 0.00030;
            case 6
                material = 'Copper / Brass';
                epsilon = 0.0000015;
            case 7
                material = 'Custom';
                epsilon = input('Enter roughness value, epsilon (m): ');
            otherwise
                error('Invalid material choice.');
        end

        K_total = 0;

        disp(' ');
        disp('Minor loss fittings/valves:');
        disp('1. 90 degree standard bend       K = 0.90');
        disp('2. 45 degree bend                K = 0.40');
        disp('3. Gate valve fully open         K = 0.15');
        disp('4. Globe valve fully open        K = 10.00');
        disp('5. Tee junction                  K = 1.80');
        disp('6. Sharp entrance                K = 0.50');
        disp('7. Pipe exit                     K = 1.00');
        disp('8. Sudden contraction            K = 0.42');
        disp('9. Sudden expansion              K = 1.00');
        disp('0. Finish adding fittings');

        while true
            fitChoice = input('Select fitting type, or 0 to finish: ');

            if fitChoice == 0
                break;
            end

            quantity = input('Enter quantity of this fitting: ');

            switch fitChoice
                case 1
                    K = 0.90;
                case 2
                    K = 0.40;
                case 3
                    K = 0.15;
                case 4
                    K = 10.00;
                case 5
                    K = 1.80;
                case 6
                    K = 0.50;
                case 7
                    K = 1.00;
                case 8
                    K = 0.42;
                case 9
                    K = 1.00;
                otherwise
                    disp('Invalid fitting choice. Try again.');
                    continue;
            end

            K_total = K_total + quantity * K;
        end

        A = pi * D^2 / 4;
        V_pipe = Q / A;
        Re = rho * V_pipe * D / mu;

        if Re < 2300
            f = 64 / Re;
            regime = 'Laminar';
        else
            f = 0.25 / (log10((epsilon / (3.7 * D)) + (5.74 / Re^0.9)))^2;
            regime = 'Turbulent';
        end

        h_major = f * (L / D) * (V_pipe^2 / (2 * g));
        h_minor = K_total * (V_pipe^2 / (2 * g));
        hL = h_major + h_minor;

    elseif pumpChoice == 2

        disp(' ');
        disp('--- Given Total Head Loss ---');

        hL = input('Enter total head loss, hL (m): ');

        D = NaN;
        L = NaN;
        mu = NaN;
        material = 'Not used';
        epsilon = NaN;
        K_total = NaN;
        A = NaN;
        V_pipe = NaN;
        Re = NaN;
        f = NaN;
        regime = 'Not calculated';
        h_major = NaN;
        h_minor = NaN;

    else

        error('Invalid pump calculation choice.');

    end

    hp = pressure_head + velocity_head + elevation_head + hL;

    pumpPower_W = (rho * g * Q * hp) / eta;
    pumpPower_kW = pumpPower_W / 1000;

    deltaP = P2 - P1;

    disp(' ');
    disp('====================================');
    disp(' PUMP RESULTS ');
    disp('====================================');

    fprintf('Datum selected: %s\n', datum);

    fprintf('\n--- Bernoulli Head Terms ---\n');
    fprintf('Pressure head difference, (P2 - P1)/(rho*g) = %.4f m\n', pressure_head);
    fprintf('Velocity head difference, (V2^2 - V1^2)/(2g) = %.4f m\n', velocity_head);
    fprintf('Elevation head difference, z2 - z1 = %.4f m\n', elevation_head);
    fprintf('Total head loss, hL = %.4f m\n', hL);

    fprintf('\nRequired pump head, hp = %.4f m\n', hp);

    fprintf('\n--- Pressure Information ---\n');
    fprintf('P1 = %.2f Pa\n', P1);
    fprintf('P2 = %.2f Pa\n', P2);
    fprintf('Pressure difference, P2 - P1 = %.2f Pa\n', deltaP);
    fprintf('Pressure difference, P2 - P1 = %.2f kPa\n', deltaP / 1000);

    if pumpChoice == 1
        fprintf('\n--- Pipe Loss Details ---\n');
        fprintf('Selected material: %s\n', material);
        fprintf('Pipe roughness, epsilon = %.8f m\n', epsilon);
        fprintf('Pipe diameter, D = %.6f m\n', D);
        fprintf('Pipe length, L = %.3f m\n', L);
        fprintf('Pipe area, A = %.6f m^2\n', A);
        fprintf('Pipe velocity, V = %.3f m/s\n', V_pipe);
        fprintf('Reynolds number, Re = %.2f\n', Re);
        fprintf('Flow regime: %s\n', regime);
        fprintf('Friction factor, f = %.5f\n', f);
        fprintf('Total minor loss coefficient, K_total = %.3f\n', K_total);
        fprintf('Major head loss = %.4f m\n', h_major);
        fprintf('Minor head loss = %.4f m\n', h_minor);
        fprintf('Total pipe head loss = %.4f m\n', hL);
    end

    fprintf('\n--- Pump Power ---\n');
    fprintf('Pump efficiency = %.2f %%\n', eta * 100);
    fprintf('Pump power = %.2f W\n', pumpPower_W);
    fprintf('Pump power = %.4f kW\n', pumpPower_kW);

elseif choice == 3

    disp('Program ended.');

else

    disp('Invalid choice.');

end