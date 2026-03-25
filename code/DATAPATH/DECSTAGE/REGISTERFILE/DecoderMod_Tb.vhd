LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
 
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--USE ieee.numeric_std.ALL;
 
ENTITY DecoderMod_Tb IS
END DecoderMod_Tb;
 
ARCHITECTURE behavior OF DecoderMod_Tb IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT DecoderMod
    PORT(
         Awr : IN  std_logic_vector(4 downto 0);
         Output : OUT  std_logic_vector(31 downto 0)
        );
    END COMPONENT;
    

   --Inputs
   signal Awr : std_logic_vector(4 downto 0) := (others => '0');

 	--Outputs
   signal Output : std_logic_vector(31 downto 0);
   -- No clocks detected in port list. Replace <clock> below with 
   -- appropriate port name 
 

 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: DecoderMod PORT MAP (
          Awr => Awr,
          Output => Output
        );



 

   -- Stimulus process
   stim_proc: process
   begin		
      -- hold reset state for 100 ns.
      wait for 100 ns;
		
		Awr <= "00001";
		wait for 100ns;

		Awr <= "11111";
		wait for 100ns;
		
      -- insert stimulus here 
		

      wait;
   end process;

END;
