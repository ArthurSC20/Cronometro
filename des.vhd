LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY des IS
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
END des;

ARCHITECTURE arch OF des IS

    SIGNAL contador : UNSIGNED(3 DOWNTO 0) := "1001"; -- Armazena o valor das unidades (0 a 9)
    SIGNAL temp_led : UNSIGNED(3 DOWNTO 0) := "0101"; -- Armazena a quantidade de dezenas/LEDs acesos

BEGIN

    PROCESS(clock, clear)
    BEGIN
        IF clear = '1' THEN -- Reset assíncrono do contador
            contador <= "1001";
            temp_led <= "0101";
        ELSIF rising_edge(clock) THEN
            IF load = '1' THEN -- Carrega os valores recebidos do contador crescente quando ocorre a troca de modo
                contador <= load_unidade;
                temp_led <= load_dezena;
            ELSIF enable = '1' THEN -- Executa a contagem apenas quando habilitado
                IF contador = "0000" THEN -- Reinicia as unidades em 9, formando um ciclo infinito
                    contador <= "1001";
                    IF temp_led = "0000" THEN -- Verifica se todos os LEDs estão apagados
                        temp_led <= "0101"; -- Acende todos os LEDs novamente, formando um ciclo infinito
                    ELSE
                        temp_led <= temp_led - 1; -- Apaga um LED a cada dezena completada
                    END IF;
                ELSE
                    contador <= contador - 1;  -- Decrementa o contador das unidades
                END IF;
            END IF;
        END IF;
    END PROCESS;
    
    -- Disponibiliza os valores atuais para o outro contador
    valor_unidade <= contador;
    valor_dezena  <= temp_led;

    -- Envia o estado dos LEDs para a saída
    led <= temp_led;

    -- Instancia o decodificador de 7 segmentos
    U_DISPLAY : ENTITY work.display
    PORT MAP(
        entrada => contador,
        saida   => saida_display
    );

END arch;