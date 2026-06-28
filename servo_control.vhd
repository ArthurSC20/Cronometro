LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY servo_control IS
    PORT(
        clock : IN STD_LOGIC;
        reset : IN STD_LOGIC;
        pause : IN STD_LOGIC;

        modo  : IN STD_LOGIC; -- 1 = asc / 0 = des

        servo_pwm1 : OUT STD_LOGIC;
        servo_pwm2 : OUT STD_LOGIC;
        servo_pwm3 : OUT STD_LOGIC;
        servo_pwm4 : OUT STD_LOGIC;
        servo_pwm5 : OUT STD_LOGIC;
        servo_pwm6 : OUT STD_LOGIC;
        servo_pwm7 : OUT STD_LOGIC;

        led1 : OUT STD_LOGIC;
        led2 : OUT STD_LOGIC;
        led3 : OUT STD_LOGIC;
        led4 : OUT STD_LOGIC;
        led5 : OUT STD_LOGIC
    );
END servo_control;

ARCHITECTURE arch OF servo_control IS

    CONSTANT TEMPO_1S : INTEGER := 27000000; -- Número de ciclos de clock necessários para gerar 1 segundo

    SIGNAL contador_1s : INTEGER RANGE 0 TO TEMPO_1S - 1 := 0;  -- Contador utilizado para dividir o clock e gerar o tick de 1 segundo
    SIGNAL tick_1s     : STD_LOGIC := '0'; -- Pulso gerado a cada 1 segundo

    SIGNAL clear_interno : STD_LOGIC; -- Sinal de reset interno (ativo em nível alto)

    SIGNAL enable_asc : STD_LOGIC := '0'; -- Habilitação do contador crescente
    SIGNAL enable_des : STD_LOGIC := '0'; -- Habilitação do contador decrescente
 
    SIGNAL load_asc : STD_LOGIC := '0'; -- Pulso de carga do contador crescente
    SIGNAL load_des : STD_LOGIC := '0'; -- Pulso de carga do contador decrescente

    SIGNAL modo_anterior : STD_LOGIC := '1'; -- Armazena o modo anterior para detectar mudanças de estado

    SIGNAL seg_asc : STD_LOGIC_VECTOR(6 DOWNTO 0); -- Saída dos segmentos produzida pelo contador crescente
    SIGNAL seg_des : STD_LOGIC_VECTOR(6 DOWNTO 0); -- Saída dos segmentos produzida pelo contador decrescente

    SIGNAL led_asc : UNSIGNED(3 DOWNTO 0); -- Estado dos LEDs do contador crescente
    SIGNAL led_des : UNSIGNED(3 DOWNTO 0); -- Estado dos LEDs do contador decrescente

    SIGNAL asc_unidade : UNSIGNED(3 DOWNTO 0); -- Valor das unidades do contador crescente
    SIGNAL asc_dezena  : UNSIGNED(3 DOWNTO 0); -- Valor das dezenas do contador crescente

    SIGNAL des_unidade : UNSIGNED(3 DOWNTO 0); -- Valor das unidades do contador decrescente
    SIGNAL des_dezena  : UNSIGNED(3 DOWNTO 0); -- Valor das dezenas do contador decrescente

    SIGNAL segmentos_final : STD_LOGIC_VECTOR(6 DOWNTO 0); -- Saída final dos segmentos enviada ao controle PWM
    SIGNAL leds_final      : UNSIGNED(3 DOWNTO 0); -- Estado final dos LEDs exibidos pelo sistema

BEGIN

    clear_interno <= NOT reset; -- Inverte o sinal de reset externo para gerar um reset interno ativo em nível alto

    PROCESS(clock, reset)
    BEGIN
        IF reset = '0' THEN -- Verifica se o sistema está em modo reset (Reset ativo em nível baixo)
            contador_1s <= 0; -- Reinicia o contador
            tick_1s <= '0'; -- Garante que o pulso de 1 segundo permaneça desativado

        ELSIF rising_edge(clock) THEN -- Identifica a borda de subida do clock 
            tick_1s <= '0';

            IF pause = '1' THEN -- Verifica se o sistema está em modo de pausa
                IF contador_1s = TEMPO_1S - 1 THEN -- Testa se já se passou 1 segundo (contador atingiu o valor máximo)
                    contador_1s <= 0; -- Reinicia o contador de 1 segundo
                    tick_1s <= '1';  -- Gera um pulso de clock de 1 segundo
                ELSE
                    contador_1s <= contador_1s + 1;  -- Continua incrementando o contador até completar 1 segundo
                END IF;
            END IF;
        END IF;
    END PROCESS;

    PROCESS(clock, reset)
    BEGIN
        IF reset = '0' THEN -- Reset ativo em nível baixo
            modo_anterior <= modo; -- Armazena o modo atual como referência inicial
            -- Garante que nenhum pulso de carga seja gerado durante o reset
            load_asc <= '0'; 
            load_des <= '0';
        ELSIF rising_edge(clock) THEN
            -- Mantém os sinais de carga desativados por padrão
            load_asc <= '0';
            load_des <= '0';
            IF modo /= modo_anterior THEN  -- Verifica se houve mudança de modo (crescente ↔ decrescente)
                IF modo = '0' THEN -- Se o novo modo for crescente, gera um pulso para carregar o ASC
                    load_asc <= '1';
                ELSE -- Caso contrário, gera um pulso para carregar o DES
                    load_des <= '1';
                END IF;
                modo_anterior <= modo; -- Atualiza o modo anterior para detectar futuras mudanças
            END IF;
        END IF;
    END PROCESS;

    PROCESS(modo, tick_1s, load_asc, load_des)
    BEGIN
        -- Desativa os dois contadores por padrão
        enable_asc <= '0';
        enable_des <= '0';
        IF load_asc = '0' AND load_des = '0' THEN -- Só permite a contagem se não estiver ocorrendo uma troca de modo
            IF modo = '0' THEN  -- Se o modo selecionado for crescente, envia o pulso de 1 segundo para o contador ASC.
                enable_asc <= tick_1s;
            ELSE -- Caso contrário, envia o pulso de 1 segundo para o contador DES.
                enable_des <= tick_1s;
            END IF;
        END IF;
    END PROCESS;

    -- Instancia o contador crescente (ASC), recebe os valores atuais do contador decrescente
    -- quando ocorre a troca de modo, permitindo continuar a contagem a partir do mesmo número.
    U_ASC: ENTITY work.asc
        PORT MAP(
            clock         => clock,
            enable        => enable_asc,
            clear         => clear_interno,

            load          => load_asc,
            load_unidade  => des_unidade,
            load_dezena   => des_dezena,

            valor_unidade => asc_unidade,
            valor_dezena  => asc_dezena,

            saida_display => seg_asc,
            led           => led_asc
        );
    
    -- Instancia o contador decrescente (DES) recebe os valores atuais do contador crescente
    -- quando ocorre a troca de modo, permitindo continuar a contagem a partir do mesmo número.
    U_DES: ENTITY work.des
        PORT MAP(
            clock         => clock,
            enable        => enable_des,
            clear         => clear_interno,

            load          => load_des,
            load_unidade  => asc_unidade,
            load_dezena   => asc_dezena,

            valor_unidade => des_unidade,
            valor_dezena  => des_dezena,

            saida_display => seg_des,
            led           => led_des
        );

    PROCESS(modo, seg_asc, seg_des, led_asc, led_des)
    BEGIN
        IF modo = '0' THEN  -- Seleciona qual contador terá sua saída exibida
            -- Modo crescente: envia os segmentos e LEDs do ASC
            segmentos_final <= seg_asc;
            leds_final      <= led_asc;
        ELSE
            -- Modo decrescente: envia os segmentos e LEDs do DES
            segmentos_final <= seg_des;
            leds_final      <= led_des;
        END IF;
    END PROCESS;

    PROCESS(leds_final)
    BEGIN
        -- Acende os LEDs de forma progressiva de acordo com o valor armazenado em leds_final
        IF leds_final = "0000" THEN -- Nenhum LED aceso
            led1 <= '0';
            led2 <= '0';
            led3 <= '0';
            led4 <= '0';
            led5 <= '0';

        ELSIF leds_final = "0001" THEN -- Acende apenas o primeiro LED
            led1 <= '1';
            led2 <= '0';
            led3 <= '0';
            led4 <= '0';
            led5 <= '0';

        ELSIF leds_final = "0010" THEN -- Acende os dois primeiros LEDs
            led1 <= '1';
            led2 <= '1';
            led3 <= '0';
            led4 <= '0';
            led5 <= '0';

        ELSIF leds_final = "0011" THEN -- Acende os três primeiros LEDs
            led1 <= '1';
            led2 <= '1';
            led3 <= '1';
            led4 <= '0';
            led5 <= '0';

        ELSIF leds_final = "0100" THEN -- Acende os quatro primeiros LEDs
            led1 <= '1';
            led2 <= '1';
            led3 <= '1';
            led4 <= '1';
            led5 <= '0';

        ELSE -- Acende todos os LEDs
            led1 <= '1';
            led2 <= '1';
            led3 <= '1';
            led4 <= '1';
            led5 <= '1';
        END IF;
    END PROCESS;

    -- Instancia o módulo de controle PWM responsável por gerar os sinais para os 7 servomotores
    U_PWM: ENTITY work.controle_pwm
        PORT MAP(
            clock      => clock, -- Clock principal do sistema
            segmentos  => segmentos_final, -- Recebe os segmentos finais do display (a, b, c, d, e, f, g)
            
            -- Sinais PWM enviados para cada servomotor
            servo_pwm1 => servo_pwm1,
            servo_pwm2 => servo_pwm2,
            servo_pwm3 => servo_pwm3,
            servo_pwm4 => servo_pwm4,
            servo_pwm5 => servo_pwm5,
            servo_pwm6 => servo_pwm6,
            servo_pwm7 => servo_pwm7
        );

END arch;