// AXI Lite Master reading data continuosly from BRAM (COE file uploaded to BRAM already, BRAM initialised with data)
// 1. Sends Read signals to AXI BRAM as Master module
// 2. Reads the data and sends it out externally as Data out
// 3. Increments read address to get ready for next transaction

module axi_bram_fsm
 (
    input  wire        clk,
    input  wire        reset_n,
    
    //AXI read signals
    output reg  [14:0] m_axi_araddr,
    output reg         m_axi_arvalid,
    input  wire        m_axi_arready,
    input  wire [31:0] m_axi_rdata,
    input  wire        m_axi_rvalid,
    output reg         m_axi_rready,

    // User output
    output reg [31:0]  data_out
);

  localparam ADDR = 1'b0,  //States
             DATA = 1'b1;

  reg state;
  reg [14:0] addr_temp;   // temporary address counter


always @(posedge clk or negedge reset_n) begin
  if (!reset_n) begin
    state         <= ADDR;
    addr_temp     <= 0;
    m_axi_arvalid <= 0;
    m_axi_rready  <= 0;
    m_axi_araddr  <= 0;
    data_out      <= 0;
  end
  else begin
    case (state)

      ADDR: begin                              //ADDRESS sending stage
        m_axi_araddr  <= addr_temp;
        m_axi_arvalid <= 1;

        if (m_axi_arvalid && m_axi_arready) begin
          m_axi_arvalid <= 0;
          m_axi_rready  <= 1;
          state <= DATA;
        end
      end

      DATA: begin                                // Reading DATA stage
        if (m_axi_rvalid && m_axi_rready) begin
          data_out <= m_axi_rdata;  // output data
          m_axi_rready <= 0;

          addr_temp <= addr_temp + 4;  // address increment
          state <= ADDR;
        end
      end

    endcase
  end
end

endmodule
