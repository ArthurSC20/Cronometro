LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY controle_pwm IS
    PORT(
        clock     : IN  STD_LOGIC;
        segmentos : IN  STD_LOGIC_VECTOR(6 DOWNTO 0);

        servo_pwm1 : OUT STD_LOGIC; -- A
        servo_pwm2 : OUT STD_LOGIC; -- B
        servo_pwm3 : OUT STD_LOGIC; -- C
        servo_pwm4 : OUT STD_LOGIC; -- D
        servo_pwm5 : OUT STD_LOGIC; -- E
        servo_pwm6 : OUT STD_LOGIC; -- F
        servo_pwm7 : OUT STD_LOGIC  -- G
    );
END controle_pwm;

ARCHITECTURE arch OF controle_pwm IS

    CONSTANT PERIODO_PWM : INTEGER := 540000; -- Número de ciclos de clock correspondentes a um período de 20 ms (frequência de atualização utilizada pelos servomotores)
    CONSTANT POS_0       : INTEGER := 27000;  -- Largura do pulso para posicionar o servo em 0°
    CONSTANT POS_90      : INTEGER := 54000;  -- Largura do pulso para posicionar o servo em 90°

    SIGNAL contador_pwm : INTEGER RANGE 0 TO PERIODO_PWM - 1 := 0; -- Contador utilizado para gerar o sinal PWM de 20 ms

    SIGNAL largura1 : INTEGER := POS_0; -- Largura do pulso PWM do servo 1
    SIGNAL largura2 : INTEGER := POS_0; -- Largura do pulso PWM do servo 2
    SIGNAL largura3 : INTEGER := POS_0; -- Largura do pulso PWM do servo 3
    SIGNAL largura4 : INTEGER := POS_0; -- Largura do pulso PWM do servo 4
    SIGNAL largura5 : INTEGER := POS_0; -- Largura do pulso PWM do servo 5
    SIGNAL largura6 : INTEGER := POS_0; -- Largura do pulso PWM do servo 6
    SIGNAL largura7 : INTEGER := POS_0; -- Largura do pulso PWM do servo 7

BEGIN
    
    PROCESS(clock)
    BEGIN
        if rising_edge(clock) THEN -- Executa as operações apenas na borda de subida do clock
            IF contador_pwm = PERIODO_PWM - 1 THEN  -- Verifica se o contador atingiu o final do período PWM (20 ms)
                contador_pwm <= 0;  -- Reinicia o contador para iniciar um novo ciclo PWM
            ELSE
                contador_pwm <= contador_pwm + 1; -- Incrementa o contador a cada ciclo de clock
            END IF;
        END IF;
    END PROCESS;

    PROCESS(segmentos)
    BEGIN
        CASE segmentos IS

            WHEN "1111110" => -- 0: A B C D E F ligados, G desligado
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_90;
                largura6 <= POS_90;
                largura7 <= POS_0;

            WHEN "0110000" => -- 1: B C ligados
                largura1 <= POS_0;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_0;
                largura5 <= POS_0;
                largura6 <= POS_0;
                largura7 <= POS_0;

            WHEN "1101101" => -- 2: A B D E G ligados
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_0;
                largura4 <= POS_90;
                largura5 <= POS_90;
                largura6 <= POS_0;
                largura7 <= POS_90;

            WHEN "1111001" => -- 3: A B C D G ligados
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_0;
                largura6 <= POS_0;
                largura7 <= POS_90;
 
            WHEN "0110011" => -- 4: B C F G ligados
                largura1 <= POS_0;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_0;
                largura5 <= POS_0;
                largura6 <= POS_90;
                largura7 <= POS_90;

            WHEN "1011011" => -- 5: A C D F G ligados
                largura1 <= POS_90;
                largura2 <= POS_0;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_0;
                largura6 <= POS_90;
                largura7 <= POS_90;

            WHEN "1011111" => -- 6: A C D E F G ligados
                largura1 <= POS_90;
                largura2 <= POS_0;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_90;
                largura6 <= POS_90;
                largura7 <= POS_90;

            WHEN "1110000" => -- 7: A B C ligados
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_0;
                largura5 <= POS_0;
                largura6 <= POS_0;
                largura7 <= POS_0;

            WHEN "1111111" => -- 8: todos ligados
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_90;
                largura6 <= POS_90;
                largura7 <= POS_90;

            WHEN "1111011" => -- 9: A B C D F G ligados
                largura1 <= POS_90;
                largura2 <= POS_90;
                largura3 <= POS_90;
                largura4 <= POS_90;
                largura5 <= POS_0;
                largura6 <= POS_90;
                largura7 <= POS_90;
 
            WHEN OTHERS => -- Estado de segurança: caso a entrada não corresponda a nenhum padrão válido, todos os servomotores são retornados para a posição inicial (0°).
                largura1 <= POS_0;
                largura2 <= POS_0;
                largura3 <= POS_0;
                largura4 <= POS_0;
                largura5 <= POS_0;
                largura6 <= POS_0;
                largura7 <= POS_0;

        END CASE;
    END PROCESS;

    -- Geração dos sete sinais PWM. Cada saída permanece em '1' durante o tempo definido pela sua largura de pulso e retorna para '0' até o início do próximo período de 20 ms.
    servo_pwm1 <= '1' WHEN contador_pwm < largura1 ELSE '0'; -- Gera o sinal PWM do servo 1
    servo_pwm2 <= '1' WHEN contador_pwm < largura2 ELSE '0'; -- Gera o sinal PWM do servo 2
    servo_pwm3 <= '1' WHEN contador_pwm < largura3 ELSE '0'; -- Gera o sinal PWM do servo 3
    servo_pwm4 <= '1' WHEN contador_pwm < largura4 ELSE '0'; -- Gera o sinal PWM do servo 4
    servo_pwm5 <= '1' WHEN contador_pwm < largura5 ELSE '0'; -- Gera o sinal PWM do servo 5
    servo_pwm6 <= '1' WHEN contador_pwm < largura6 ELSE '0'; -- Gera o sinal PWM do servo 6
    servo_pwm7 <= '1' WHEN contador_pwm < largura7 ELSE '0'; -- Gera o sinal PWM do servo 7

END arch;