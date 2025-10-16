library ieee;
use ieee.std_logic_1164.all;

-- GMII - Gigabit Media-Independent Interface
--- Interface between MAC and PHY, operating at up to 1 Gbps. 
--- Uses data interface clock of 125 MHz. Backwards compatible with MII.
--- Can operate on fallback speeds of 10 / 100 Mbps.

entity gmii is
  port(
    gtx_clk           : out std_logic; --gigabit clock (125MHz)
    tx_clk            : out std_logic; --10/100 Mb/s clock (2.5MHz / 25MHz)
    tx_data           : out std_logic_vector(7 downto 0);
    tx_enable         : out std_logic;
    tx_error          : out std_logic;
    rx_clk            : in  std_logic;
    rx_data           : in  std_logic_vector(7 downto 0);
    rx_valid          : in  std_logic;
    rx_error          : in  std_logic;
    collision_detect  : in  std_logic; -- half-duplex only
    carrier_sense     : in  std_logic; -- half-duplex only
    mdc               : in    std_logic;  -- management interface clock
    mdio              : inout  std_logic); -- management interface i/o bidirectional pin
end entity gmii;

architecture behavior of gmii is
end architecture behavior;

