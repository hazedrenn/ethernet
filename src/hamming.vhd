library ieee;
use ieee.std_logic_1164.all;

entity hamming is
  generic(
    M: natural := 5;
    N: natural := 8);
  port(
    data: in std_logic_vector(M-1 downto 0);
    data_out : out std_logic_vector(N-1 downto 0);
end entity hamming;

architecture behavior of hamming is
  -- constants
  constant R : natural := N-M;
  -- signals
  signal redundant : std_logic_vector(R-1 downto 0);
begin
  
end architecture behavior;
