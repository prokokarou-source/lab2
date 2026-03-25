LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY DECSTAGE_Tb IS
END DECSTAGE_Tb;
 
ARCHITECTURE behavior OF DECSTAGE_Tb IS 
 
    COMPONENT DECSTAGE
    PORT(
         Instr           : IN  std_logic_vector(31 downto 0);
         RF_WrEn         : IN  std_logic;
         ALU_out         : IN  std_logic_vector(31 downto 0);
         MEM_out         : IN  std_logic_vector(31 downto 0);
         RF_WrData_sel   : IN  std_logic;
         Rf_B_sel        : IN  std_logic;
         CloudControl    : IN  std_logic_vector(1 downto 0);
         Clk             : IN  std_logic;
         Rst             : IN  std_logic;
         Immed           : OUT std_logic_vector(31 downto 0);
         RF_A            : OUT std_logic_vector(31 downto 0);
         RF_B            : OUT std_logic_vector(31 downto 0)
        );
    END COMPONENT;
    
   -- Inputs
   signal Instr         : std_logic_vector(31 downto 0) := (others => '0');
   signal RF_WrEn       : std_logic := '0';
   signal ALU_out       : std_logic_vector(31 downto 0) := (others => '0');
   signal MEM_out       : std_logic_vector(31 downto 0) := (others => '0');
   signal RF_WrData_sel : std_logic := '0';
   signal Rf_B_sel      : std_logic := '0';
   signal CloudControl  : std_logic_vector(1 downto 0) := (others => '0');
   signal Clk           : std_logic := '0';
   signal Rst           : std_logic := '0';

   -- Outputs
   signal Immed : std_logic_vector(31 downto 0);
   signal RF_A  : std_logic_vector(31 downto 0);
   signal RF_B  : std_logic_vector(31 downto 0);

   -- Clock period
   constant Clk_period : time := 10 ns;

   -- 4-bit nibble to hex char
   function nibble_to_hex(n : std_logic_vector(3 downto 0)) return character is
   begin
      case n is
         when "0000" => return '0';
         when "0001" => return '1';
         when "0010" => return '2';
         when "0011" => return '3';
         when "0100" => return '4';
         when "0101" => return '5';
         when "0110" => return '6';
         when "0111" => return '7';
         when "1000" => return '8';
         when "1001" => return '9';
         when "1010" => return 'A';
         when "1011" => return 'B';
         when "1100" => return 'C';
         when "1101" => return 'D';
         when "1110" => return 'E';
         when "1111" => return 'F';
         when others => return 'X';
      end case;
   end function;

   -- 32-bit vector to hex string
   function to_hex_string(slv : std_logic_vector(31 downto 0)) return string is
      variable result : string(1 to 8);
   begin
      result(1) := nibble_to_hex(slv(31 downto 28));
      result(2) := nibble_to_hex(slv(27 downto 24));
      result(3) := nibble_to_hex(slv(23 downto 20));
      result(4) := nibble_to_hex(slv(19 downto 16));
      result(5) := nibble_to_hex(slv(15 downto 12));
      result(6) := nibble_to_hex(slv(11 downto 8));
      result(7) := nibble_to_hex(slv(7 downto 4));
      result(8) := nibble_to_hex(slv(3 downto 0));
      return result;
   end function;

BEGIN
 
   uut: DECSTAGE PORT MAP (
      Instr         => Instr,
      RF_WrEn       => RF_WrEn,
      ALU_out       => ALU_out,
      MEM_out       => MEM_out,
      RF_WrData_sel => RF_WrData_sel,
      Rf_B_sel      => Rf_B_sel,
      CloudControl  => CloudControl,
      Clk           => Clk,
      Rst           => Rst,
      Immed         => Immed,
      RF_A          => RF_A,
      RF_B          => RF_B
   );

   -- Clock
   Clk_process : process
   begin
      Clk <= '0';
      wait for Clk_period/2;
      Clk <= '1';
      wait for Clk_period/2;
   end process;
 
   -- Stimulus
   stim_proc: process
   begin

      ----------------------------------------------------------------
      -- TEST 1: Reset
      ----------------------------------------------------------------
      report "TEST 1: Reset DECSTAGE";
      Rst <= '1';
      RF_WrEn <= '0';
      Instr <= (others => '0');
      wait for Clk_period;
      Rst <= '0';
      wait for 1 ns;

      report "STATE 1: RF_A=" & to_hex_string(RF_A) &
             " RF_B=" & to_hex_string(RF_B) &
             " Immed=" & to_hex_string(Immed);

      assert RF_A = x"00000000" report "TEST 1 failed: RF_A not zero after reset" severity error;
      assert RF_B = x"00000000" report "TEST 1 failed: RF_B not zero after reset" severity error;

      ----------------------------------------------------------------
      -- TEST 2: Write ALU_out to R1
      -- Awr = Instr(20 downto 16) = 00001
      ----------------------------------------------------------------
      report "TEST 2: Write ALU_out to R1";
      ALU_out <= x"F000000F";
      RF_WrData_sel <= '0';  -- from ALU
      RF_WrEn <= '1';

      -- rs=00000, Awr=00001, rd=00000, imm=0000
      Instr <= "00000000000100000000000000000000";
      wait for Clk_period;

      RF_WrEn <= '0';
      wait for 1 ns;

      -- Read R1 from RF_A
      Instr <= "00001000000000000000000000000000"; -- rs=00001
      wait for 1 ns;

      report "STATE 2: RF_A=" & to_hex_string(RF_A) &
             " RF_B=" & to_hex_string(RF_B);

      assert RF_A = x"F000000F" report "TEST 2 failed: R1 was not written from ALU_out" severity error;

      ----------------------------------------------------------------
      -- TEST 3: Write MEM_out to R2
      -- Awr = 00010
      ----------------------------------------------------------------
      report "TEST 3: Write MEM_out to R2";
      MEM_out <= x"0FFFFFF0";
      RF_WrData_sel <= '1';  -- from MEM
      RF_WrEn <= '1';

      -- rs=00000, Awr=00010, rd=00000, imm=0000
      Instr <= "00000000001000000000000000000000";
      wait for Clk_period;

      RF_WrEn <= '0';
      wait for 1 ns;

      -- Read R2 from RF_A
      Instr <= "00010000000000000000000000000000"; -- rs=00010
      wait for 1 ns;

      report "STATE 3: RF_A=" & to_hex_string(RF_A);

      assert RF_A = x"0FFFFFF0" report "TEST 3 failed: R2 was not written from MEM_out" severity error;

      ----------------------------------------------------------------
      -- TEST 4: RF_B_sel = 0 => RF_B reads Instr(15 downto 11)
      -- Read R1 from RF_A and R2 from RF_B
      ----------------------------------------------------------------
      report "TEST 4: RF_B_sel = 0";
      Rf_B_sel <= '0';

      -- rs=00001, Awr(not used)=00000, rd field bits15..11 = 00010
      -- Instr(25..21)=00001, Instr(20..16)=00000, Instr(15..11)=00010
      Instr <= "00001000000000100000000000000000";
      wait for 1 ns;

      report "STATE 4: RF_A=" & to_hex_string(RF_A) &
             " RF_B=" & to_hex_string(RF_B);

      assert RF_A = x"F000000F" report "TEST 4 failed: RF_A is not R1" severity error;
      assert RF_B = x"0FFFFFF0" report "TEST 4 failed: RF_B is not R2 when Rf_B_sel=0" severity error;

      ----------------------------------------------------------------
      -- TEST 5: RF_B_sel = 1 => RF_B reads Instr(20 downto 16)
      -- Read R1 from RF_A and R2 from RF_B again, but now via bits 20..16
      ----------------------------------------------------------------
      report "TEST 5: RF_B_sel = 1";
      Rf_B_sel <= '1';

      -- rs=00001, bits20..16 = 00010, bits15..11 arbitrary
      Instr <= "00001000010000000000000000000000";
      wait for 1 ns;

      report "STATE 5: RF_A=" & to_hex_string(RF_A) &
             " RF_B=" & to_hex_string(RF_B);

      assert RF_A = x"F000000F" report "TEST 5 failed: RF_A is not R1" severity error;
      assert RF_B = x"0FFFFFF0" report "TEST 5 failed: RF_B is not R2 when Rf_B_sel=1" severity error;

      ----------------------------------------------------------------
      -- TEST 6: CloudControl = 00 => Zero Fill
      -- input = F234 => 0000F234
      ----------------------------------------------------------------
      report "TEST 6: Cloud zero fill";
      CloudControl <= "00";
      Instr <= "00000000000000001111001000110100"; -- imm = F234
      wait for 1 ns;

      report "STATE 6: Immed=" & to_hex_string(Immed);

      assert Immed = x"0000F234" report "TEST 6 failed: Zero fill incorrect" severity error;

      ----------------------------------------------------------------
      -- TEST 7: CloudControl = 01 => Sign Extend
      -- input = F234 => FFFFF234
      ----------------------------------------------------------------
      report "TEST 7: Cloud sign extend";
      CloudControl <= "01";
      Instr <= "00000000000000001111001000110100"; -- imm = F234
      wait for 1 ns;

      report "STATE 7: Immed=" & to_hex_string(Immed);

      assert Immed = x"FFFFF234" report "TEST 7 failed: Sign extend incorrect" severity error;

      ----------------------------------------------------------------
      -- TEST 8: CloudControl = 10 => Imm << 16
      -- input = 1234 => 12340000
      ----------------------------------------------------------------
      report "TEST 8: Cloud upper immediate";
      CloudControl <= "10";
      Instr <= "00000000000000000001001000110100"; -- imm = 1234
      wait for 1 ns;

      report "STATE 8: Immed=" & to_hex_string(Immed);

      assert Immed = x"12340000" report "TEST 8 failed: Upper immediate incorrect" severity error;

      ----------------------------------------------------------------
      -- TEST 9: CloudControl = 11 => Sign Extend and shift left by 2
      -- input = 0003 => 0000000C
      ----------------------------------------------------------------
      report "TEST 9: Cloud sign extend and shift left by 2";
      CloudControl <= "11";
      Instr <= "00000000000000000000000000000011"; -- imm = 0003
      wait for 1 ns;

      report "STATE 9: Immed=" & to_hex_string(Immed);

      assert Immed = x"0000000C" report "TEST 9 failed: Sign extend + shift left 2 incorrect" severity error;

      ----------------------------------------------------------------
      -- TEST 10: CloudControl = 11 with negative immediate
      -- input = FFFF => FFFFFFFC
      ----------------------------------------------------------------
      report "TEST 10: Cloud sign extend and shift left by 2 with negative immediate";
      CloudControl <= "11";
      Instr <= "00000000000000001111111111111111"; -- imm = FFFF (-1)
      wait for 1 ns;

      report "STATE 10: Immed=" & to_hex_string(Immed);

      assert Immed = x"FFFFFFFC" report "TEST 10 failed: Negative sign extend + shift incorrect" severity error;

      report "All DECSTAGE tests completed successfully." severity note;

      wait;
   end process;

END;