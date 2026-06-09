library ieee;
use ieee.std_logic_1164.all;

entity masina_za_kafu_tb is
end masina_za_kafu_tb;

architecture Test of masina_za_kafu_tb is

    -- Component Declaration for the Unit Under Test (UUT)
    component masina_za_kafu
        port(
            iCLK    : in  std_logic;
            iRST    : in  std_logic;
            iCOIN   : in std_logic_vector(7 downto 0);
            iSELECT : in std_logic_vector(1 downto 0);
            iCANCEL : in std_logic;
            iWATER  : in std_logic;
            iBEANS  : in std_logic;
            oCHANGE : out std_logic_vector(7 downto 0);
            oDONE   : out std_logic;
            oTOTAL_AMOUNT : out std_logic_vector(7 downto 0);
            oERROR  : out std_logic;
            oCANCEL : out std_logic;
            oTIME1  : out std_logic_vector(6 downto 0);
            oTIME2  : out std_logic_vector(6 downto 0)
        );
    end component;

    -- Signali DUT-a (s-prefiks)
    signal sCLK       : std_logic := '0';
    signal sRST       : std_logic := '0';
    signal sCOIN      : std_logic_vector(7 downto 0) := (others => '0');
    signal sSELECT    : std_logic_vector(1 downto 0) := "00";
    signal sCANCEL    : std_logic := '0';
    signal sWATER     : std_logic := '1';
    signal sBEANS     : std_logic := '1';

    signal sCHANGE    : std_logic_vector(7 downto 0);
    signal sDONE      : std_logic;
    signal sTOTAL_AMOUNT : std_logic_vector(7 downto 0);
    signal sERROR     : std_logic;
    signal sCANCEL_OUT : std_logic;
    signal sTIME1     : std_logic_vector(6 downto 0);
    signal sTIME2     : std_logic_vector(6 downto 0);

    constant iCLK_PERIOD : time := 10 ns;

begin

    -- Instanciranje DUT
    DUT: entity work.masina_za_kafu
        port map (
            iCLK => sCLK,
            iRST => sRST,
            iCOIN => sCOIN,
            iSELECT => sSELECT,
            iCANCEL => sCANCEL,
            iWATER => sWATER,
            iBEANS => sBEANS,
            oCHANGE => sCHANGE,
            oDONE => sDONE,
            oTOTAL_AMOUNT => sTOTAL_AMOUNT,
            oERROR => sERROR,
            oCANCEL => sCANCEL_OUT,
            oTIME1 => sTIME1,
            oTIME2 => sTIME2
        );
		  
    clk_process : process
    begin
        while true loop
            sCLK <= '0';
            wait for iCLK_PERIOD/2;
            sCLK <= '1';
            wait for iCLK_PERIOD/2;
        end loop;
    end process;
	 
    stim_proc: process
    begin
        -------------------------------------------------
        -------------------------------------------------
        -- Reset
        sRST <= '1';
        wait for 2*iCLK_PERIOD;
        sRST <= '0';
        wait for iCLK_PERIOD;
 
  ---------------------------------------------------
--sedmosegmentni displeji
sCOIN <= "01100100";
wait for 2*iCLK_PERIOD;

sCOIN <= "00000000";
sSELECT <= "11";
wait until sDONE = '1';

wait for iCLK_PERIOD;
sSELECT <= "00";

        ----------------------------------------
        -- vracanje kusura
        sCOIN <= "01000110"; -- 70
       wait for 2*iCLK_PERIOD;

        sCOIN <= "00000000";
        wait for 2*iCLK_PERIOD;

 
  sSELECT <= "01"; -- espresso
        wait for iCLK_PERIOD;
 wait  for 30* iCLK_PERIOD;

wait for iCLK_PERIOD;
sSELECT <= "00";

        --------------------------------------
        --cancel
        sCOIN <= "00110010";
        wait for iCLK_PERIOD;
        sCOIN <= "00000000";
        wait for 2*iCLK_PERIOD;


        sCANCEL <= '1';
        wait for 2*iCLK_PERIOD;

        sCANCEL <= '0';
        wait for iCLK_PERIOD;

        --------------------------------------------
 --error i resetovanje
        sCOIN <= "00110010";
        wait for iCLK_PERIOD;
        sCOIN <= "00000000";

        sSELECT <= "01";
        sWATER <= '0';
        wait for 5*iCLK_PERIOD;
 
 
  sRST <= '1';
  wait for 2*iCLK_PERIOD;
  sRST <= '0';
sWATER <= '1';


sCOIN <= "00110010";
wait for iCLK_PERIOD;
sCOIN <= "00000000";
sSELECT <= "01";
sBEANS<= '0';
wait for 10*iCLK_PERIOD;
 
 
  sRST <= '1';
  wait for 2*iCLK_PERIOD;
  sRST <= '0';
sBEANS <= '1';

-------------------------------------------------
-- malo novca
sCOIN <= "00001100";
wait for iCLK_PERIOD;
sCOIN <= "00000000";
wait for iCLK_PERIOD;

sSELECT <= "01";
wait for 5*iCLK_PERIOD;

-------------------------------------------
--otkazivanje
sCOIN <= "00110010";
wait for iCLK_PERIOD;
sCOIN <= "00000000";

sSELECT <= "01";
wait for iCLK_PERIOD;

sCANCEL <= '1';
wait for iCLK_PERIOD;
sCANCEL <= '0';
wait for iCLK_PERIOD;

--------------------------------------
--biram pice pre nego sto ubacim pare

sSELECT <= "10";
wait for iCLK_PERIOD;
sCOIN <= "00110010";
wait for iCLK_PERIOD;
sCOIN <= "00000000";
-------------------------------------------------
        --  Ubacivanje novcica dva puta
        sCOIN <= "00011110"; -- 30
        wait for iCLK_PERIOD;
        sCOIN <= "00000000";
        wait for iCLK_PERIOD;

        sCOIN <= "00011110"; -- 30
        wait for iCLK_PERIOD;
        sCOIN <= "00000000";
        wait for iCLK_PERIOD;

        sSELECT <= "01"; -- espresso
        wait until sDONE = '1';
        wait for iCLK_PERIOD;

        wait;
    end process;

end architecture;