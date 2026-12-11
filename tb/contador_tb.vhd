--------------------------------------------------------------------------------
-- Test Sequencer Integrado: contador_tb
-- Combina en un único entorno VHDL-2008:
--   - UVVM  : Reloj, pulsos, logging jerárquico y check_value.
--   - OSVVM : Aleatorización (RandomPkg) y cobertura funcional (CoveragePkg).
--   - PSL   : Aserciones y cobertura verificadas dinámicamente por GHDL (-fpsl).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library uvvm_util;
context uvvm_util.uvvm_util_context;

library osvvm;
use osvvm.RandomPkg.all;
use osvvm.CoveragePkg.all;
use osvvm.CoveragePtPkg.all;

entity contador_tb is
end entity contador_tb;

architecture func of contador_tb is
  constant C_WIDTH      : positive := 8;
  constant C_CLK_PERIOD : time     := 10 ns;

  signal clk   : std_logic;
  signal rst   : std_logic := '0';
  signal load  : std_logic := '0';
  signal en    : std_logic := '0';
  signal d_in  : std_logic_vector(C_WIDTH - 1 downto 0) := (others => '0');
  signal q_out : std_logic_vector(C_WIDTH - 1 downto 0);

  shared variable v_cov_load : CovPType;
begin

  i_th : entity work.contador_th
    generic map (
      WIDTH      => C_WIDTH,
      CLK_PERIOD => C_CLK_PERIOD
    )
    port map (
      clk   => clk,
      rst   => rst,
      load  => load,
      en    => en,
      d_in  => d_in,
      q_out => q_out
    );

  p_main : process
    variable v_rnd       : RandomPType;
    variable v_load_val  : std_logic_vector(C_WIDTH - 1 downto 0);
    variable v_steps     : integer;
    variable v_expected  : unsigned(C_WIDTH - 1 downto 0);
  begin
    set_log_file_name("log/contador_uvvm.log");
    set_alert_file_name("log/contador_alerts.log");
    enable_log_msg(ALL_MESSAGES);
    disable_log_msg(ID_POS_ACK);

    log(ID_LOG_HDR, "VERIFICACION INTEGRADA: GHDL + PSL + OSVVM + UVVM", C_SCOPE);

    -- Inicializar OSVVM (semilla y bins de cobertura)
    v_rnd.InitSeed("vhdl_docker_wsl2");
    v_cov_load.AddBins("Cero",        GenBin(0));
    v_cov_load.AddBins("Rango Bajo",  GenBin(1, 127));
    v_cov_load.AddBins("Rango Alto",  GenBin(128, 254));
    v_cov_load.AddBins("Maximo 0xFF", GenBin(255));

    wait for C_CLK_PERIOD;

    -- 1. Reset inicial
    log(ID_SEQUENCER, "Aplicando reset sincrono inicial", C_SCOPE);
    gen_pulse(rst, clk, 3, "Reset inicial");
    wait_num_rising_edge(clk, 1);
    check_value(q_out, x"00", ERROR, "Comprobando reset q_out = 0x00", C_SCOPE);

    -- 2. Pruebas aleatorias guiadas por cobertura con OSVVM
    for i in 1 to 12 loop
      if i = 1 then
        v_load_val := x"00";
      elsif i = 2 then
        v_load_val := x"FF";
      else
        v_load_val := v_rnd.RandSlv(C_WIDTH);
      end if;
      v_steps := v_rnd.RandInt(1, 6);

      log(ID_SEQUENCER, "Iteracion " & to_string(i) &
          " | Precarga=0x" & to_hstring(v_load_val) &
          " | Incrementos=" & to_string(v_steps), C_SCOPE);

      -- Precarga
      d_in <= v_load_val;
      gen_pulse(load, clk, 1, "Pulso de precarga");
      wait_num_rising_edge(clk, 1);
      check_value(q_out, v_load_val, ERROR, "Verificando precarga", C_SCOPE);
      v_cov_load.ICover(to_integer(unsigned(v_load_val)));

      -- Cuenta N ciclos
      en <= '1';
      wait_num_rising_edge(clk, v_steps);
      en <= '0';
      wait_num_rising_edge(clk, 1);

      v_expected := unsigned(v_load_val) + to_unsigned(v_steps, C_WIDTH);
      check_value(q_out, std_logic_vector(v_expected), ERROR, "Verificando cuenta tras incrementos", C_SCOPE);
    end loop;

    -- 3. Reporte final de cobertura OSVVM y alertas UVVM
    log(ID_LOG_HDR, "REPORTE DE COBERTURA FUNCIONAL (OSVVM)", C_SCOPE);
    v_cov_load.WriteBin;

    wait for 3 * C_CLK_PERIOD;
    report_alert_counters(FINAL);
    log(ID_LOG_HDR, "FIN DE LA SIMULACION", C_SCOPE);
    std.env.stop;
    wait;
  end process p_main;

end architecture func;
