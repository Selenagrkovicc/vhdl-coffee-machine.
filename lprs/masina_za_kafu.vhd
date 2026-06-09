library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity masina_za_kafu is
    port (
        -- ULAZI
        iCLK    : in std_logic; -- Takt
        iRST    : in std_logic; -- Sinhroni reset

        iCOIN   : in std_logic_vector(7 downto 0); -- Ubaceni novac
        iSELECT : in std_logic_vector(1 downto 0); -- Izbor kafe (1-nije izabrano, 2-espreso, 3-produzena sa mlekom, 4-latte)

 
        iCANCEL : in std_logic; -- Otkazivanje porudzbine

        iWATER  : in std_logic; -- Ima vode
        iBEANS  : in std_logic; -- Ima kafe

        -- IZLAZI
        oCHANGE        : out std_logic_vector(7 downto 0); -- Kusur
        oDONE          : out std_logic; -- Kafa je gotova
        oTOTAL_AMOUNT  : out std_logic_vector(7 downto 0); -- Ukupan ubacen novac
        oERROR         : out std_logic;  -- Greska
 oCANCEL        : out std_logic;
 oTIME1         : out std_logic_vector(6 downto 0); -- prvi sedmosegmentni displej
 oTIME2         : out std_logic_vector(6 downto 0)  -- drugi sedmosegmentni displej
    );
end entity;

architecture rtl of masina_za_kafu is

type state_type is (
WAITING,
INSERT_COIN,
SELECT_DRINK,
PREPARING,
READY,
CANCEL,
ERROR
);


    signal sSTATE, sNEXT_STATE : state_type;
    signal sMONEY  : std_logic_vector(7 downto 0);
    signal sPRICE   : std_logic_vector(7 downto 0);
    signal sCHANGE  : std_logic_vector(7 downto 0);

    signal sWAIT  : std_logic_vector(5 downto 0);
    signal sMAX_TIME : std_logic_vector(5 downto 0);

    signal sDONE : std_logic;
    signal sENOUGH_MONEY : std_logic;

signal sBEANS_OK : std_logic;
signal sWATER_OK : std_logic;
signal sTIME1 :  std_logic_vector(6 downto 0);
signal sTIME2 :  std_logic_vector(6 downto 0);

begin
    -----------------------------------------------------
    -- REGISTAR STANJA
    ---------------------------------------------
    process(iCLK) begin
        if rising_edge(iCLK) then
            if iRST = '1' then
                sSTATE <= WAITING;
            else
                sSTATE <= sNEXT_STATE;
            end if;
        end if;
    end process;

    -----------------------------------------------
    --  FSM PRELAZI
    --------------------------------------------
    process(sSTATE, iCANCEL,iCOIN, iSELECT,sMONEY,sPRICE,sWAIT,sMAX_TIME, sENOUGH_MONEY, sDONE, iWATER, iBEANS) begin
case sSTATE is

when WAITING =>
if iCOIN /= "00000000" then
sNEXT_STATE <= INSERT_COIN;
else
sNEXT_STATE <= sSTATE;
end if; -- Ukoliko nije ubacen novcic stanje ostaje u waiting

when INSERT_COIN =>
    if iCANCEL = '1' then
        sNEXT_STATE <= CANCEL;
    elsif sENOUGH_MONEY = '1' then
        sNEXT_STATE <= SELECT_DRINK;
    else
        sNEXT_STATE <= INSERT_COIN;
    end if;






            when SELECT_DRINK =>
if iCANCEL = '1' then
sNEXT_STATE <= CANCEL;

elsif iSELECT = "00" then
sNEXT_STATE <= SELECT_DRINK;   -- još nije izabrano piće

elsif sENOUGH_MONEY = '1' then
   sNEXT_STATE <= PREPARING;
else
   sNEXT_STATE <= SELECT_DRINK;
end if;


when PREPARING =>
if iWATER = '0' or iBEANS = '0' then
sNEXT_STATE <= ERROR;  -- Greška ako nema vode ili kafe
elsif sWAIT > sMAX_TIME then
sNEXT_STATE <= ERROR;  -- Greška ako je brojač prešao maksimalno vreme
elsif sDONE = '1' then
sNEXT_STATE <= READY;  -- Zavrsena priprema do karaja
else
sNEXT_STATE <= sSTATE;
end if;


            when READY =>
sNEXT_STATE <= WAITING; -- ne treba nikakav poseban uslov da bi preso u waiting, ostace jedan takt u ready, i odma se promeniti


            when CANCEL =>
                sNEXT_STATE <= WAITING;  -- ne treba nikakav poseban uslov da bi preso u waiting, ostace jedan takt u cancel, i odma se promeniti

            when ERROR =>
if iRST = '1' then
sNEXT_STATE <= WAITING; -- potrebno je restartovati da bi iz errora preslo u waiting
else
sNEXT_STATE <= ERROR;
end if;
when others =>
sNEXT_STATE <= WAITING;
        end case;
    end process;

    ------------------------------------------------------------------
    -- MONEY COUNTER I LOGIKA VRACANJA KUSURA U SVIM STANJIMA
    ------------------------------------------------------------------
process(iCLK)
begin
    if rising_edge(iCLK) then
        if iRST = '1' then
            sMONEY  <= "00000000";
            sCHANGE <= "00000000";
        else
            case sSTATE is

                when WAITING =>
sMONEY <= "00000000";
sCHANGE <= "00000000";


                when INSERT_COIN =>
                    sMONEY <= sMONEY + iCOIN; -- brojac novca, (iCOIN ce u test bencu biti ukljucen samo JEDAN takt pa nece dolaziti do sabiranja iste vrednosti vise puta)
                    sCHANGE <= "00000000";

                when READY =>
                    sCHANGE <= sMONEY - sPRICE; -- racunamo kususr na kraju pripreme
                    sMONEY  <= "00000000"; -- vracamo pare na nulu kad smo vratii kusur

                when CANCEL =>
                    sCHANGE <= sMONEY; -- vracamo ceo ubačeni novac jer je radnja prekinuta
                    sMONEY  <= "00000000"; --  vracamo pare na nulu kad smo vratii kusur

                when ERROR =>
                    sCHANGE <= sMONEY; -- vracamo ceo ubačeni novac jer je doslo do greske
                    sMONEY  <= "00000000"; --  vracamo pare na nulu kad smo vratii kusur

                when others =>
                    sMONEY <= sMONEY; -- novac se ne menja u ostalim stanjima i ne izbacuje kusur
                    sCHANGE <= "00000000";

            end case;
        end if;
    end if;
end process;


    ------------------------------------------------------------------
    -- DEKODER CENE
    ------------------------------------------------------------------
    process(iSELECT) -- svako pice ima razlicitu cenu
    begin
        case iSELECT is
            when "11" => sPRICE <= "01000110";
            when "01" => sPRICE <= "00110010";
            when "10" => sPRICE <= "00111100";
            when others => sPRICE <= "00000000"; -- nismo jos izabrali pice
        end case;
    end process;

    ------------------------------------------------------------------
    -- MONEY COMP
    ------------------------------------------------------------------
sENOUGH_MONEY <= '1' when sMONEY >= sPRICE else '0';    --da li ima dovoljno para
    ------------------------------------------------------------------
    -- WATER COMP, da li ima vode
    ------------------------------------------------------------------
sWATER_OK <= '1' when sSTATE=PREPARING and iWATER = '1' else '0';
    ------------------------------------------------------------------
    -- BEANS COMP, da li ima kafe
    ------------------------------------------------------------------
sBEANS_OK <= '1' when sSTATE=PREPARING and iBEANS= '1' and iWATER='1' else '0';
    ------------------------------------------------------------------
    -- DEKODER VREMENA PRIPREME, ne treba svakoj kafi isto vremena da se napravi
    ------------------------------------------------------------------
    process(iSELECT)
    begin
        case iSELECT is
            when "00" => sMAX_TIME <= "000000";
            when "01" => sMAX_TIME <= "001111";
            when "10" => sMAX_TIME <= "010100";
            when others => sMAX_TIME <=  "011110";
        end case;
    end process;


    ------------------------------------------------------------------
    -- BROJAČ VREMENA
    ------------------------------------------------------------------
    process(iCLK)
    begin
        if rising_edge(iCLK) then
            if iRST = '1' then
                sWAIT <= (others => '0');
            elsif sSTATE = PREPARING then
if sBEANS_OK='1'and sMAX_TIME/= "000000" then --ukoliko predje maksimalno vreme potrebno za pripremu vraca se na nula
if sWAIT  < sMAX_TIME then
sWAIT  <= sWAIT  + 1; --brojac
end if;
end if;
            else
                sWAIT  <= "000000";         -- ako nije u prepairing stanju onda je nula
            end if;
        end if;
    end process;

sDONE<= '1' when sWAIT=sMAX_TIME else '0'; -- gotovo je kad je proslo isto vremena kolko je potrebno za pravljenje te kafe
     ------------------------------------------------------------------
    -- SEDMOSEGMENTNI DISPLEJ
    ------------------------------------------------------------------
process (sWAIT) begin
if sWAIT < 10 then
sTIME1 <= "0000001"; --prikaz prvog broja (1,2,3 jer je max vreme pripreme 30)
elsif sWAIT < 20 and sWAIT > 9 then
sTIME1 <= "1001111";
elsif sWAIT < 30 and sWAIT > 19 then
sTIME1 <= "0010010";
else
sTIME1 <= "0000110";
end if;
end process;

process (sWAIT) begin
if (sWAIT = 0 or sWAIT = 10 or sWAIT = 20 or sWAIT = 30) then   --prikaz drugog broja(0,1,2,3,4,5,6,7,8,9,)
sTIME2 <= "0000001";
elsif (sWAIT = 1 or sWAIT = 11 or sWAIT = 21) then
sTIME2 <= "1001111";
elsif (sWAIT = 2 or sWAIT = 12 or sWAIT = 22) then
sTIME2 <= "0010010";
elsif (sWAIT = 3 or sWAIT = 13 or sWAIT = 23) then
sTIME2 <= "0000110";
elsif (sWAIT = 4 or sWAIT = 14 or sWAIT = 24) then
sTIME2 <= "1001100";
elsif (sWAIT = 5 or sWAIT = 15 or sWAIT = 25) then
sTIME2 <= "0100100";
elsif (sWAIT = 6 or sWAIT = 16 or sWAIT = 26) then
sTIME2 <= "0100000";
elsif (sWAIT = 7 or sWAIT = 17 or sWAIT = 27) then
sTIME2 <= "0001111";
elsif (sWAIT = 8 or sWAIT = 18 or sWAIT = 28) then
sTIME2 <= "0000000";
else
sTIME2 <= "0000100";
end if;
end process;


    ------------------------------------------------------------------
    -- SVI IZLAZI
    ------------------------------------------------------------------
    oDONE <= sDONE;
    oERROR <= '1' when sSTATE = ERROR else '0';
oCANCEL <= '1' when sSTATE = CANCEL else '0';
    oCHANGE <= sCHANGE;
    oTOTAL_AMOUNT <= sMONEY;
oTIME1<=sTIME1;
    oTIME2<=sTIME2;
end architecture;