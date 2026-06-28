LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY display IS
	PORT(
		entrada	:	IN	UNSIGNED (3 DOWNTO 0);
		saida	:	OUT	STD_LOGIC_VECTOR (6 DOWNTO 0)
	);
END display;

ARCHITECTURE arch OF display IS
BEGIN
	PROCESS(entrada)
	BEGIN
		CASE entrada IS -- Seleciona qual número será exibido no display
			WHEN "0000" => 
				saida <= "1111110"; -- Exibe o número 0
			WHEN "0001" =>
				saida <= "0110000"; -- Exibe o número 1
			WHEN "0010" =>
				saida <= "1101101"; -- Exibe o número 2
			WHEN "0011" =>
				saida <= "1111001"; -- Exibe o número 3
			WHEN "0100" =>
				saida <= "0110011"; -- Exibe o número 4
			WHEN "0101" =>
				saida <= "1011011"; -- Exibe o número 5
			WHEN "0110" =>
				saida <= "1011111"; -- Exibe o número 6
			WHEN "0111" =>
				saida <= "1110000"; -- Exibe o número 7
			WHEN "1000" =>
				saida <= "1111111"; -- Exibe o número 8
			WHEN "1001" =>
				saida <= "1111011"; -- Exibe o número 9
			WHEN OTHERS =>
				saida <= "0000000"; -- Para valores inválidos, apaga todos os segmentos
		END CASE;
	END PROCESS;
END arch;