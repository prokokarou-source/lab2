LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY RegisterFile_Tb IS
END RegisterFile_Tb;

ARCHITECTURE behavior OF RegisterFile_Tb IS 
 
    COMPONENT RegisterFile
    PORT(
         Ard1  : IN  std_logic_vector(4 downto 0);
         Ard2  : IN  std_logic_vector(4 downto 0);
         Awr   : IN  std_logic_vector(4 downto 0);
         Dout1 : OUT std_logic_vector(31 downto 0);
         Dout2 : OUT std_logic_vector(31 downto 0);
         Din   : IN  std_logic_vector(31 downto 0);
         WrEn  : IN  std_logic;
         Clk   : IN  std_logic;
         Rst   : IN  std_logic
    );
    END COMPONENT;
    
   -- Inputs
   signal Ard1 : std_logic_vector(4 downto 0) := (others => '0');
   signal Ard2 : std_logic_vector(4 downto 0) := (others => '0');
   signal Awr  : std_logic_vector(4 downto 0) := (others => '0');
   signal Din  : std_logic_vector(31 downto 0) := (others => '0');
   signal WrEn : std_logic := '0';
   signal Clk  : std_logic := '0';
   signal Rst  : std_logic := '0';

   -- Outputs
   signal Dout1 : std_logic_vector(31 downto 0);
   signal Dout2 : std_logic_vector(31 downto 0);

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
 
   uut: RegisterFile
   PORT MAP (
      Ard1  => Ard1,
      Ard2  => Ard2,
      Awr   => Awr,
      Dout1 => Dout1,
      Dout2 => Dout2,
      Din   => Din,
      WrEn  => WrEn,
      Clk   => Clk,
      Rst   => Rst
   );

   -- Clock process
   Clk_process : process
   begin
      Clk <= '0';
      wait for Clk_period/2;
      Clk <= '1';
      wait for Clk_period/2;
   end process;
 
   -- Stimulus process
   stim_proc: process
   begin

      ----------------------------------------------------------------
      -- TEST 1: Reset and read R0 from both ports
      ----------------------------------------------------------------
      report "TEST 1: Reset and read R0 from both ports";
      Rst  <= '1';
      WrEn <= '0';
      Ard1 <= "00000";
      Ard2 <= "00000";
      Awr  <= "00000";
      Din  <= x"00000000";
      wait for Clk_period;

      report "STATE 1: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Awr="  & integer'image(to_integer(unsigned(Awr))) &
             " Din="  & to_hex_string(Din) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " WrEn=" & std_logic'image(WrEn) &
             " Rst="  & std_logic'image(Rst);

      assert Dout1 = x"00000000" report "TEST 1 failed: Dout1 of R0 is not zero" severity error;
      assert Dout2 = x"00000000" report "TEST 1 failed: Dout2 of R0 is not zero" severity error;

      ----------------------------------------------------------------
      -- TEST 2: Write FFFFFFFF to R1
      ----------------------------------------------------------------
      report "TEST 2: Write FFFFFFFF to R1";
      Rst  <= '0';
      WrEn <= '1';
      Awr  <= "00001";
      Din  <= x"FFFFFFFF";
      wait for Clk_period;

      Ard1 <= "00001";
      Ard2 <= "00000";
      WrEn <= '0';
      wait for 1 ns;

      report "STATE 2: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Awr="  & integer'image(to_integer(unsigned(Awr))) &
             " Din="  & to_hex_string(Din) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " WrEn=" & std_logic'image(WrEn) &
             " Rst="  & std_logic'image(Rst);

      assert Dout1 = x"FFFFFFFF" report "TEST 2 failed: R1 was not written correctly" severity error;
      assert Dout2 = x"00000000" report "TEST 2 failed: R0 should still be zero" severity error;

      ----------------------------------------------------------------
      -- TEST 3: Write 0000000F to R2
      ----------------------------------------------------------------
      report "TEST 3: Write 0000000F to R2";
      WrEn <= '1';
      Awr  <= "00010";
      Din  <= x"0000000F";
      wait for Clk_period;

      Ard1 <= "00010";
      Ard2 <= "00000";
      WrEn <= '0';
      wait for 1 ns;

      report "STATE 3: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Awr="  & integer'image(to_integer(unsigned(Awr))) &
             " Din="  & to_hex_string(Din) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " WrEn=" & std_logic'image(WrEn) &
             " Rst="  & std_logic'image(Rst);

      assert Dout1 = x"0000000F" report "TEST 3 failed: R2 was not written correctly" severity error;

      ----------------------------------------------------------------
      -- TEST 4: Read two different registers simultaneously
      -- Ard1 = R1, Ard2 = R2
      ----------------------------------------------------------------
      report "TEST 4: Read R1 and R2 simultaneously";
      Ard1 <= "00001";
      Ard2 <= "00010";
      wait for 1 ns;

      report "STATE 4: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2);

      assert Dout1 = x"FFFFFFFF" report "TEST 4 failed: Dout1 is not R1 value" severity error;
      assert Dout2 = x"0000000F" report "TEST 4 failed: Dout2 is not R2 value" severity error;

      ----------------------------------------------------------------
      -- TEST 5: WrEn = 0, try to overwrite R1, should remain unchanged
      ----------------------------------------------------------------
      report "TEST 5: WrEn=0, R1 must not change";
      WrEn <= '0';
      Awr  <= "00001";
      Din  <= x"12345678";
      wait for Clk_period;

      Ard1 <= "00001";
      Ard2 <= "00010";
      wait for 1 ns;

      report "STATE 5: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Awr="  & integer'image(to_integer(unsigned(Awr))) &
             " Din="  & to_hex_string(Din) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " WrEn=" & std_logic'image(WrEn);

      assert Dout1 = x"FFFFFFFF" report "TEST 5 failed: R1 changed although WrEn=0" severity error;
      assert Dout2 = x"0000000F" report "TEST 5 failed: R2 changed unexpectedly" severity error;

      ----------------------------------------------------------------
      -- TEST 6: Try to write AAAAAAAA to R0, but R0 must remain zero
      ----------------------------------------------------------------
      report "TEST 6: Try to write to R0, R0 must remain zero";
      WrEn <= '1';
      Awr  <= "00000";
      Din  <= x"AAAAAAAA";
      wait for Clk_period;

      WrEn <= '0';
      Ard1 <= "00000";
      Ard2 <= "00001";
      wait for 1 ns;

      report "STATE 6: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Awr="  & integer'image(to_integer(unsigned(Awr))) &
             " Din="  & to_hex_string(Din) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " WrEn=" & std_logic'image(WrEn);

      assert Dout1 = x"00000000" report "TEST 6 failed: R0 changed but it must remain zero" severity error;
      assert Dout2 = x"FFFFFFFF" report "TEST 6 failed: R1 changed unexpectedly" severity error;

      ----------------------------------------------------------------
      -- TEST 7: Reset again and verify values cleared / R0 still zero
      ----------------------------------------------------------------
      report "TEST 7: Reset again";
      Rst  <= '1';
      WrEn <= '0';
      wait for Clk_period;

      Ard1 <= "00001";
      Ard2 <= "00010";
      wait for 1 ns;

      report "STATE 7: Ard1=" & integer'image(to_integer(unsigned(Ard1))) &
             " Ard2=" & integer'image(to_integer(unsigned(Ard2))) &
             " Dout1=" & to_hex_string(Dout1) &
             " Dout2=" & to_hex_string(Dout2) &
             " Rst=" & std_logic'image(Rst);

      assert Dout1 = x"00000000" report "TEST 7 failed: R1 not cleared after reset" severity error;
      assert Dout2 = x"00000000" report "TEST 7 failed: R2 not cleared after reset" severity error;

      report "All Register File tests completed successfully." severity note;

      wait;
   end process;

END;