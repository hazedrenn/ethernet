library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

library work;
use work.my_package.all;

entity frame_gen_tb is
  generic(DATA_LENGTH : natural := 46);
end entity frame_gen_tb;

architecture behavior of frame_gen_tb is
  function slv_to_ascii(
    slv: std_logic_vector ) return character is
  begin
    return character'val(to_integer(unsigned(slv)));
  end function slv_to_ascii;
  component frame_gen is
    generic(
      DATA_LENGTH     : natural range 46 to 1500 := DATA_LENGTH);
    port(
      clock           : in  std_logic;
      reset           : in  std_logic;
      start_transmit  : in  std_logic;
      preamble        : in  std_logic_vector(63 downto 0);
      data_in         : in  std_logic_vector(8*DATA_LENGTH-1 downto 0);
      dest_address    : in  std_logic_vector(47 downto 0);
      src_address     : in  std_logic_vector(47 downto 0);
      frame_check_seq : in  std_logic_vector(31 downto 0);
      data_out        : out std_logic_vector( 7 downto 0));
  end component frame_gen;

  signal s_clock           : std_logic;
  signal s_reset           : std_logic;
  signal s_start_transmit  : std_logic;
  signal s_preamble        : std_logic_vector(63 downto 0);
  signal s_data_in         : std_logic_vector(8*DATA_LENGTH-1 downto 0);
  signal s_dest_address    : std_logic_vector(47 downto 0);
  signal s_src_address     : std_logic_vector(47 downto 0);
  signal s_frame_check_seq : std_logic_vector(31 downto 0);
  signal s_data_out        : std_logic_vector( 7 downto 0);
  signal s_frame           : std_logic_vector(8*10-1 downto 0);

  constant PERIOD : time := 1 ns;
begin
  inst_frame_gen : frame_gen port map(
      clock           => s_clock          ,
      reset           => s_reset          ,
      start_transmit  => s_start_transmit ,
      preamble        => s_preamble       ,
      data_in         => s_data_in        ,
      dest_address    => s_dest_address   ,
      src_address     => s_src_address    ,
      frame_check_seq => s_frame_check_seq,
      data_out        => s_data_out       );

  clock_gen: process
  begin
    s_clock <= '1';
    wait for PERIOD/2;
    s_clock <= '0';
    wait for PERIOD/2;
  end process;

  print_frame: process
  begin
    s_frame <= s_frame(s_frame'length-s_data_out'length-1 downto 0) & s_data_out;
    wait for PERIOD;
  end process;

  stimulus: process
    variable v_data : std_logic_vector(8*DATA_LENGTH-1 downto 0) := (others => '0');
    variable char   : std_logic_vector(7 downto 0) := x"B5";
  begin
    s_reset <= '0';
    wait for PERIOD;
    s_reset <= '1';
    wait for PERIOD;
    s_reset <= '0';
    wait for PERIOD;

    for i in 0 to DATA_LENGTH-1 loop
      v_data(v_data'length-8*i-1 downto v_data'length-8*(i+1)) := std_logic_vector(to_unsigned(i, 8));
    end loop;

    s_start_transmit  <= '1';
    s_preamble        <= x"F000_0000_0000_0000";
    s_dest_address    <= x"FC00_0000_ABCD";
    s_src_address     <= x"FC00_0000_EF01";
    s_data_in         <= v_data;
    s_frame_check_seq <= x"6969_6969";
    wait for PERIOD;
    s_start_transmit <= '0';
    wait for PERIOD;

    for i in 0 to 10 loop
      s_start_transmit <= '0';
      wait for PERIOD*10;
      print(to_hstring(s_frame));
    end loop;

    finish;
  end process;
end architecture behavior;
