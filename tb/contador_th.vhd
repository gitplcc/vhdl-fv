--------------------------------------------------------------------------------
-- Test Harness UVVM: contador_th
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

library uvvm_util;
context uvvm_util.uvvm_util_context;

entity contador_th is
  generic (
    WIDTH      : positive := 8;
    CLK_PERIOD : time     := 10 ns
  );
  port (
    clk   : out std_logic;
    rst   : in  std_logic;
    load  : in  std_logic;
    en    : in  std_logic;
    d_in  : in  std_logic_vector(WIDTH - 1 downto 0);
    q_out : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity contador_th;

architecture struct of contador_th is
  signal clk_i   : std_logic := '0';
  signal clk_ena : boolean   := true;
begin

  clock_generator(clk_i, clk_ena, CLK_PERIOD, "CLK_100MHz");
  clk <= clk_i;

  i_dut : entity work.contador_load_rst
    generic map (WIDTH => WIDTH)
    port map (
      clk   => clk_i,
      rst   => rst,
      load  => load,
      en    => en,
      d_in  => d_in,
      q_out => q_out
    );

end architecture struct;
