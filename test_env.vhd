----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01.03.2026 20:36:37
-- Design Name: 
-- Module Name: test_env - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL; 

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is
component MPG
    Port(enable: out STD_LOGIC;
    btn: in STD_LOGIC;
    clk:in STD_LOGIC);
end component;

component IFetch
Port(Jump: in std_logic;
    JumpAddress: in std_logic_vector(31 downto 0);
    PCSrc: in std_logic;
    BranchAddress: in std_logic_vector(31 downto 0);
    EN: in std_logic;
    RST: in std_logic;
    CLK: in std_logic; 
    instruction: out std_logic_vector(31 downto 0);
    pc: out std_logic_vector(31 downto 0);
    JmpR: in std_logic;
    JRAddress: in std_logic_vector(31 downto 0));
end component;

component ID 
     Port(
     regwr : in std_logic; 
     instr: in std_logic_vector(25 downto 0);
     WA: in std_logic_vector(4 downto 0);
     en: in std_logic;
     extop: in std_logic; 
     wd: in std_logic_vector(31 downto 0);
     rd1: out std_logic_vector(31 downto 0);
     rd2: out std_logic_vector(31 downto 0);
     func: out std_logic_vector(5 downto 0);
     sa: out std_logic_vector(4 downto 0);
     ext_imm: out std_logic_vector(31 downto 0);
     clk: in std_logic;
     rt: out std_logic_vector(4 downto 0);
     rd: out std_logic_vector(4 downto 0)
     );
end component;

component UC 
Port(
    instr: in std_logic_vector(5 downto 0);
    bne: out std_logic;
    jmpr: out std_logic;
    regdst: out std_logic;
    extop: out std_logic;
    alusrc: out std_logic;
    branch: out std_logic;
    jump: out std_logic;
    aluop: out std_logic_vector(2 downto 0);
    memwrite: out std_logic;
    memtoreg: out std_logic;
    regwrite: out std_logic
);
end component;

component SSD
    Port(
    clk: in STD_LOGIC;
    digits: in STD_LOGIC_VECTOR(31 downto 0);
    an: out STD_LOGIC_VECTOR(7 downto 0);
    cat: out STD_LOGIC_VECTOR(6 downto 0));
end component;

component ex
    Port(
         RD1: in std_logic_vector(31 downto 0);
         RD2: in std_logic_vector(31 downto 0);
         ALUSrc: in std_logic; 
         Ext_Imm: in std_logic_vector(31 downto 0);
         sa: in std_logic_vector(4 downto 0);
         func: in std_logic_vector(5 downto 0);
         ALUOp: in std_logic_vector(2 downto 0);
         PC4: in std_logic_vector(31 downto 0);
         GTZ: out std_logic; 
         Zero: out std_logic;
         ALURes: out std_logic_vector(31 downto 0);
         BrAddr: out std_logic_vector(31 downto 0);
         regdst: in std_logic;
         rt: in std_logic_vector(4 downto 0);
         rd: in std_logic_vector(4 downto 0);
         rWA: out std_logic_vector(4 downto 0)
         );
end component;

component MEM
    Port(
    MemWrite: in std_logic;  
    ALURESin: in std_logic_vector( 31 downto 0);
    RD2: in std_logic_vector(31 downto 0);
    CLK: in std_logic;
    EN: in std_logic;
    MemData: out std_logic_vector(31 downto 0);
    ALURESout: out std_logic_vector(31 downto 0));
end component;

signal digits, instr, pc4: std_logic_vector(31 downto 0):=(others=>'0');
signal en:STD_LOGIC:='0';

signal regdst, extop, alusrc, branch, bne, jump, jmpr, memwrite, memtoreg, regwrite: std_logic:='0';
signal aluop: std_logic_vector(2 downto 0):="000";

signal rd1, rd2, ext_imm: std_logic_vector(31 downto 0);
signal func: std_logic_vector(5 downto 0);
signal sa: std_logic_vector(4 downto 0);

signal gtz, zero: std_logic;
signal alures, braddr, memdata, alures_out, wd: std_logic_vector(31 downto 0);
signal pcsrc: std_logic;
signal jump_address: std_logic_vector(31 downto 0);
signal rwa_out: std_logic_vector(4 downto 0);


signal Instr_IF_ID: std_logic_vector(31 downto 0);
signal PCp4_IF_ID: std_logic_vector(31 downto 0);

signal RegDst_ID_EX: std_logic;
signal ALUSrc_ID_EX: std_logic;
signal Branch_ID_EX: std_logic;
signal ALU_Op_ID_EX: std_logic_vector(2 downto 0);
signal MemWrite_ID_EX: std_logic;
signal MemToReg_ID_EX: std_logic;
signal RegWrite_ID_EX: std_logic;
signal RD1_ID_EX: std_logic_vector(31 downto 0);
signal RD2_ID_EX: std_logic_vector(31 downto 0);
signal Imm_ID_EX: std_logic_vector(31 downto 0);
signal func_ID_EX: std_logic_vector(5 downto 0);
signal sa_ID_EX: std_logic_vector(4 downto 0);
signal rt_ID_EX: std_logic_vector(4 downto 0);
signal rd_ID_EX: std_logic_vector(4 downto 0);
signal PCp4_ID_EX: std_logic_vector(31 downto 0);

signal Branch_EX_MEM: std_logic;
signal MemWr_EX_MEM: std_logic;
signal Mem2R_EX_MEM: std_logic;
signal RegWr_EX_MEM: std_logic;
signal Zero_EX_MEM: std_logic;
signal BrAddr_EX_MEM: std_logic_vector(31 downto 0);
signal AluRes_EX_MEM: std_logic_vector(31 downto 0);
signal WA_EX_MEM: std_logic_vector(4 downto 0);
signal RD2_EX_MEM: std_logic_vector(31 downto 0);

signal RegWr_MEM_WB: std_logic;
signal Mem2R_MEM_WB: std_logic;
signal ALURes_MEM_WB: std_logic_vector(31 downto 0);
signal MemData_MEM_WB: std_logic_vector(31 downto 0);
signal WA_MEM_WB: std_logic_vector(4 downto 0);


begin
wd <= ALURes_MEM_WB when Mem2R_MEM_WB = '0' else MemData_MEM_WB;
pcsrc <= Branch_EX_MEM and Zero_EX_MEM;
jump_address <= PCp4_IF_ID(31 downto 28) & Instr_IF_ID(25 downto 0) & "00";

monopulse: MPG port map(en, btn(0), clk);
display: SSD port map(clk=> clk, digits => digits, an=> an, cat=> cat);
fetch: IFetch port map(jump, jump_address, pcsrc, BrAddr_EX_MEM, en, btn(1), clk, instr, pc4, jmpr, rd1);
id_instr: ID port map(RegWr_MEM_WB, Instr_IF_ID(25 downto 0), wa_MEM_WB, en, extop,wd, rd1, rd2, func, sa, ext_imm, clk,open,open);
control_unit: UC port map(Instr_IF_ID(31 downto 26), bne, jmpr, regdst, extop, alusrc, branch, jump, aluop, memwrite, memtoreg, regwrite);
execute: ex port map(RD1_ID_EX, RD2_ID_EX, ALUSrc_ID_EX,Imm_ID_EX, sa_ID_EX, func_ID_EX,ALU_Op_ID_EX,PCp4_ID_EX,gtz,zero,alures,braddr, RegDst_ID_EX, rt_ID_EX, rd_ID_EX, rwa_out);
memory: MEM port map(MemWr_EX_MEM, AluRes_EX_MEM, RD2_EX_MEM, clk, en, memdata, alures_out);

process(sw(7 downto 5), instr, pc4, RD1_ID_EX, RD2_ID_EX, Imm_ID_EX, AluRes_EX_MEM, MemData_MEM_WB, wd)
    begin
        case sw(7 downto 5) is
            when "000" => digits <= instr;
            when "001" => digits <= pc4;
            when "010" => digits <= RD1_ID_EX;
            when "011" => digits <= RD2_ID_EX;
            when "100" => digits <= Imm_ID_EX;
            when "101" => digits <= AluRes_EX_MEM;
            when "110" => digits <= MemData_MEM_WB; 
            when "111" => digits <= wd;  
            when others => digits <= (others => '0');
        end case;
    end process;
    
process(clk)
begin
    if rising_edge(clk) then
        if en='1' then
            --1.IF/ID
            Instr_IF_ID<=instr;
            PCp4_IF_ID<=pc4;
            
            --2.ID/EX
            RegDst_ID_EX<=regdst;
            ALUSrc_ID_EX<=alusrc;
            Branch_ID_EX   <= branch;
            ALU_Op_ID_EX   <= aluop;
            MemWrite_ID_EX <= memwrite;
            MemToReg_ID_EX <= memtoreg;
            RegWrite_ID_EX <= regwrite;
            RD1_ID_EX      <= rd1;
            RD2_ID_EX      <= rd2;
            Imm_ID_EX      <= ext_imm;
            func_ID_EX     <= func;
            sa_ID_EX       <= sa;
            rt_ID_EX       <= Instr_IF_ID(20 downto 16);
            rd_ID_EX       <= Instr_IF_ID(15 downto 11);
            PCp4_ID_EX     <= PCp4_IF_ID;
            
            --3.EX/MEM
            Branch_EX_MEM <= Branch_ID_EX;
            MemWr_EX_MEM  <= MemWrite_ID_EX;
            Mem2R_EX_MEM  <= MemToReg_ID_EX;
            RegWr_EX_MEM  <= RegWrite_ID_EX;
            Zero_EX_MEM   <= zero;
            BrAddr_EX_MEM <= braddr;
            AluRes_EX_MEM <= alures;
            RD2_EX_MEM    <= RD2_ID_EX;
            WA_EX_MEM     <= rwa_out;
            
            --4.MEM/WB
            RegWr_MEM_WB   <= RegWr_EX_MEM;
            Mem2R_MEM_WB   <= Mem2R_EX_MEM;
            ALURes_MEM_WB  <= alures_out; 
            MemData_MEM_WB <= memdata;
            WA_MEM_WB      <= WA_EX_MEM;
         end if;
     end if;
end process;
            
    
led(12 downto 0) <= aluop & regdst & extop & alusrc & branch & jump & memwrite & memtoreg & regwrite & bne & jmpr;
led(15 downto 13) <= (others => '0');


end Behavioral;
