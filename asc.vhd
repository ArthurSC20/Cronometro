LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY asc IS
    PORT(
        clock         : IN  STD_LOGIC;
        enable        : IN  STD_LOGIC;
        clear         : IN  STD_LOGIC;

        load          : IN  STD_LOGIC;
        load_unidade  : IN  UNSIGNED(3 DOWNTO 0);
        load_dezena   : IN  UNSIGNED(3 DOWNTO 0);

        valor_unidade : OUT UNSIGNED(3 DOWNTO 0);
        valor_dezena  : OUT UNSIGNED(3 DOWNTO 0);

        saida_display : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
        led           : OUT UNSIGNED(3 DOWNTO 0)
    );
END asc;

ARCHITECTURE arch OF asc IS

    SIGNAL contador : UNSIGNED(3 DOWNTO 0) := "0000";
    SIGNAL temp_led : UNSIGNED(3 DOWNTO 0) := "0000";

BEGIN

    PROCESS(clock, clear)
    BEGIN
        IF clear = '1' THEN -- Reset assíncrono: reinicia o contador e apaga todos os LEDs
            contador <= "0000";
            temp_led <= "0000";
        ELSIF rising_edge(clock) THEN
            IF load = '1' THEN -- Carrega os valores recebidos do contador decrescente quando ocorre a troca de modo
                contador <= load_unidade;
                temp_led <= load_dezena;
            ELSIF enable = '1' THEN -- Executa a contagem somente quando habilitado
                IF contador = "1001" THEN -- Verifica se as unidades chegaram ao valor máximo (9)
                    contador <= "0000"; -- Reinicia as unidades em 0, formando um ciclo infinito
                    IF temp_led = "0101" THEN -- Verifica se todos os LEDs estão acesos
                        temp_led <= "0000"; -- Apaga todos os LEDs e reinicia o ciclo
                    ELSE
                        temp_led <= temp_led + 1; -- Acende mais um LED a cada dezena completada
                    END IF;
                ELSE
                    contador <= contador + 1; -- Incrementa o contador das unidades
                END IF;
            END IF;
        END IF;
    END PROCESS;

    valor_unidade <= contador; -- Disponibiliza o valor atual das unidades
    valor_dezena  <= temp_led; -- Disponibiliza o valor atual das dezenas/LEDs

    led <= temp_led; -- Envia o estado atual dos LEDs para a saída

    -- Instancia o decodificador para o display de 7 segmentos
    U_DISPLAY : ENTITY work.display
    PORT MAP(
        entrada => contador,
        saida   => saida_display
    );

END arch;