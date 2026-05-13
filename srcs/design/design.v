`timescale 1ns / 1ps

module ALU_8_Bit #(parameter Op_bits = 8,CMD_bits  =4) (
    input CLK,
    input RST,
    input [1:0] INP_VALID,
    input MODE,
    input [CMD_bits -1 :0]CMD,
    input CE,
    input [Op_bits-1:0]OPA,
    input [Op_bits-1:0]OPB,
    input CIN,

    output reg ERR,
    output reg [2*Op_bits-1:0]RES,
    output reg OFLOW,
    output reg COUT,
    output reg G,
    output reg L,
    output reg E
    );
reg [2*Op_bits-1:0]mul_d1=0,temp=0;
reg ERR1;               
reg [2*Op_bits-1:0]RES1;
reg OFLOW1;             
reg COUT1;              
reg G1;                 
reg L1;                
reg E1;                  
    reg [Op_bits-1:0] RES_OpBits;
    //For 1 Clock cycle 
     always@(posedge CLK or posedge RST)
     begin     
     if (RST) begin
         RES   <= 0;   
         COUT  <= 1'b0;
         OFLOW <= 1'b0;
         G     <= 1'b0;
         E     <= 1'b0;
         L     <= 1'b0;
         ERR   <= 1'bz;
     end
     else
     begin
         RES   <= RES1  ;
         COUT  <= COUT1 ;
         OFLOW <= OFLOW1;
         G     <= G1    ;
         E     <= E1   ;
         L     <= L1    ;
         ERR   <= ERR1  ;
         end
     end
    //ALU LOGIC           
    always@(posedge CLK or posedge RST)
    begin
        if(RST)
        begin
               RES1  <= 0;
               COUT1 <= 1'b0;
               OFLOW1<= 1'b0;
               G1    <= 1'b0;
               E1    <= 1'b0;
               L1    <= 1'b0;
               ERR1  <= 1'b0;
        end
        else begin
            if(CE)  begin
              // Arithmetic
              if(MODE) 
              begin 
                   RES1  <= 0;
                   COUT1 <= 1'b0;
                   OFLOW1<= 1'b0;
                   G1    <= 1'b0;
                   E1    <= 1'b0;
                   L1    <= 1'b0;
                   ERR1  <= 1'b0;
                   case(CMD)
                   0:
                   begin 
                        if(INP_VALID == 2'b11)
                        begin
                             temp = OPA + OPB;
                             RES1 <= temp;
                             COUT1 <= temp[Op_bits];
                        end
                        else ERR1 <= 1'b1;
                   end
                   1:
                   begin 
                        if(INP_VALID == 2'b11)
                        begin
                            temp = OPA - OPB;      
                            RES1 <= temp;          
                            COUT1 <= temp[Op_bits];
                        end
                        else ERR1 <= 1'b1;   
                   end
                   2:
                   begin 
                        if(INP_VALID == 2'b11)
                        begin
                            temp = OPA + OPB + CIN;
                            RES1 <= temp;  
                            COUT1 <= temp[Op_bits];
                        end
                        else ERR1 <= 1'b1;
                   end
                   3:
                   begin
                        if(INP_VALID == 2'b11)
                        begin
                            temp = OPA - OPB - CIN;
                            RES1 <= temp;  
                            COUT1 <= temp[Op_bits];
                        end
                        else ERR1 <= 1'b1;
                   end
                   4:
                   begin
                        if(INP_VALID[0]) RES1[Op_bits-1:0]  <= OPA + 1;
                       else ERR1 <= 1'b1;
                   end
                   5:
                   begin
                        if(INP_VALID[0]) RES1[Op_bits-1:0] <= OPA - 1;
                        else ERR1 <= 1'b1;
                   end
                   6:
                   begin
                        if(INP_VALID[1]) RES1[Op_bits-1:0] <= OPB + 1;
                        else ERR1 <= 1'b1;
                   end
                   7:
                   begin
                        if(INP_VALID[1])RES1[Op_bits-1:0] <= OPB - 1;
                        else ERR1 <= 1'b1;
                   end
                   8:
                   begin
                        if(INP_VALID == 2'b11)
                        begin 
                             if(OPA > OPB) G1 <= 1'b1;
                             else if(OPA == OPB) E1 <= 1'b1;
                             else L1 <= 1'b1;
                        end
                        else ERR1 <= 1'b1;
                   end
                   9:
                   begin
                        if(INP_VALID == 2'b11)
                        begin
                         mul_d1 <= (OPA+1) * (OPB+1);
                         RES1 <= mul_d1;
                         mul_d1 <=0;
                        end
                        else ERR1 <= 1'b1;
                   end
                   10:
                   begin
                        if(INP_VALID == 2'b11) begin
                         mul_d1 <= (OPA << 1) * (OPB);
                         RES1 <= mul_d1;
                         mul_d1 <=0;
                        end
                        else ERR1 <= 1'b1;
                   end
                   11:
                   begin
                         if(INP_VALID == 2'b11) 
                         begin
                            temp = $signed(OPA) + $signed(OPB);
                             RES1 <= temp;
                            COUT1 <= temp[Op_bits];
                            if ((OPA[Op_bits-1] == OPB[Op_bits-1]) && (temp[Op_bits-1] != OPA[Op_bits-1])) OFLOW1 <= 1'b1;
                            else OFLOW1 <= 1'b0;
                            if($signed(OPA) > $signed(OPB)) G1 <= 1'b1;
                            else if($signed(OPA) == $signed(OPB)) E1 <= 1'b1;
                            else L1 <= 1'b1;
                         end
                          else ERR1 <= 1'b1;
                    end
                   12:
                   begin
                         if(INP_VALID == 2'b11) 
                         begin
                                temp = $signed(OPA) - $signed(OPB);
                                RES1 <= temp;
                                COUT1 <= temp[Op_bits];
                                if ((OPA[Op_bits-1] != OPB[Op_bits-1]) && (temp[Op_bits-1] != OPA[Op_bits-1])) OFLOW1 <= 1'b1;
                                else OFLOW1 <= 1'b0;
                                if($signed(OPA) > $signed(OPB)) G1 <= 1'b1;
                                else if($signed(OPA) == $signed(OPB)) E1 <= 1'b1;
                                else L1 <= 1'b1;
                         end
                          else ERR1 <= 1'b1;
                   end
                   default: ERR1 <= 1'b1;
                endcase
               end
               // Logical 
               else 
               begin
                   RES_OpBits  <= 0;
                   COUT1 <= 1'b0;
                   OFLOW1<= 1'b0;
                   G1    <= 1'b0;
                   E1    <= 1'b0;
                   L1    <= 1'b0;
                   ERR1  <= 1'b0;
                   case(CMD)
                   0:
                   begin
                       if(INP_VALID == 2'b11)  RES_OpBits <= OPA & OPB;
                       else ERR1 <= 1'b1; 
                   end
                   1:
                   begin
                        if(INP_VALID == 2'b11) RES_OpBits <= ~(OPA & OPB);
                        else ERR1 <= 1'b1;
                   end

                   2:
                   begin
                        if(INP_VALID == 2'b11) RES_OpBits <= OPA | OPB;
                        else ERR1 <= 1'b1;
                   end
                   3:
                   begin
                        if(INP_VALID == 2'b11) RES_OpBits <= ~(OPA | OPB);
                       else ERR1 <= 1'b1;
                   end
                   4:
                   begin
                        if(INP_VALID == 2'b11) RES_OpBits <= OPA ^ OPB;
                        else ERR1 <= 1'b1; 
                   end
                   5:
                   begin
                        if(INP_VALID == 2'b11) RES_OpBits <= OPA ~^ OPB;
                        else ERR1 <= 1'b1; 
                   end
                   6:
                   begin
                        if(INP_VALID[0]) RES_OpBits <= ~OPA;
                        else ERR1 <= 1'b1; 
                   end
                   7:
                   begin
                        if(INP_VALID[1]) RES_OpBits <= ~OPB;
                        else ERR1 <= 1'b1; 
                   end
                   8:
                   begin
                        if(INP_VALID[0]) RES_OpBits <= OPA >> 1;
                        else ERR1 <= 1'b1; 
                   end

                   9:
                   begin
                        if(INP_VALID[0]) RES_OpBits <= OPA << 1;
                        else ERR1 <= 1'b1; 
                   end
                   10:
                   begin
                        if(INP_VALID[1]) RES_OpBits <= OPB >> 1;
                        else ERR1 <= 1'b1; 
                   end
                   11:
                   begin
                        if(INP_VALID[1]) RES_OpBits <= OPB << 1;
                        else ERR1 <= 1'b1; 
                   end
                   12: 
                   begin
                        if(INP_VALID == 2'b11 && OPB[(Op_bits)- 1:$clog2(Op_bits)+1] == 0) ERR1 <= 1'b0;
                        else ERR1 <= 1'b1;
                        RES_OpBits <= (OPA << OPB[$clog2(Op_bits)-1:0]) | (OPA >> (Op_bits - OPB[$clog2(Op_bits)-1:0]));
                   end
                   13: 
                   begin
                        if(INP_VALID == 2'b11 && OPB[(Op_bits)- 1:$clog2(Op_bits)+1] == 0) ERR1 <= 0;
                        else ERR1 <= 1'b1;
                        RES_OpBits <= (OPA >> OPB[$clog2(Op_bits)-1:0]) | (OPA << (Op_bits - OPB[$clog2(Op_bits)-1:0]));
                   end
                   default: ERR1 <= 1'b1;
                   endcase
                    RES1 <= RES_OpBits;
               end
            end
        end 
   end
endmodule
