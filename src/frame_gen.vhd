library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity frame_gen is
  generic(
    DATA_LENGTH : natural range 46 downto 1500 := 46);
  port(
    clock           : in  std_logic;
    reset           : in  std_logic;
    start_transmit  : in  std_logic;
    preamble        : in  std_logic_vector(63 downto 0);
    data_in         : in  std_logic_vector(8*DATA_LENGTH-1 downto 0);
    dest_address    : in  std_logic_vector(47 downto 0);
    src_address     : in  std_logic_vector(47 downto 0);
    frame_check_seq : in  std_logic_vector(31 downto 0);

    data_out        : out std_logic_vector(7 downto 0);
    valid_out       : out std_logic;
    ready_in        : in  std_logic;
    last            : out std_logic);
end entity frame_gen;

architecture behavior of frame_gen is
  signal frame : std_logic_vector(208+8*DATA_LENGTH-1 downto 0);
begin
  process(clock)
    variable type_length : std_logic_vector(15 downto 0) := (others => '0');
  begin
    if reset then
      frame    <= (others => 'X');
      data_out <= (others => 'X');
    elsif rising_edge(clock) then
      if start_transmit then
        type_length := std_logic_vector(to_unsigned(frame'length, 16));
        frame       <= preamble 
                     & dest_address 
                     & src_address 
                     & type_length 
                     & data_in 
                     & frame_check_seq;
      else
        frame       <= frame sll 8;
        data_out    <= frame(frame'length-1 downto frame'length-data_out'length);
      end if;
    end if;
  end process;
end architecture behavior;
