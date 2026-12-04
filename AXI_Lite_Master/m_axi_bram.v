//Testbench acting as a Master for AXI lite. Connecting AXI BRAM Slave with BRAM Memory
// 1. Writes to the memory
// 2. Reads back from the same address 

module m_axi_bram;

  reg clk = 0;
  reg reset_n;


  // Write Address
  reg  [14:0] m_axi_awaddr;
  reg         m_axi_awvalid;
  wire        m_axi_awready;

  // Write Data
  reg  [31:0] m_axi_wdata;
  reg  [3:0]  m_axi_wstrb;
  reg         m_axi_wvalid;
  wire        m_axi_wready;

  // Write Response
  wire [1:0]  m_axi_bresp;
  wire        m_axi_bvalid;
  reg         m_axi_bready;

  // Read Address
  reg  [14:0] m_axi_araddr;
  reg         m_axi_arvalid;
  wire        m_axi_arready;

  // Read Data
  wire [31:0] m_axi_rdata;
  wire [1:0]  m_axi_rresp;
  wire        m_axi_rvalid;
  reg         m_axi_rready;

  s_axi_bram_wrapper dut (
    .s_axi_aclk_0    (clk),
    .s_axi_aresetn_0 (reset_n),
    .S_AXI_0_awaddr  (m_axi_awaddr),
    .S_AXI_0_awvalid (m_axi_awvalid),
    .S_AXI_0_awready (m_axi_awready),
    .S_AXI_0_wdata   (m_axi_wdata),
    .S_AXI_0_wstrb   (m_axi_wstrb),
    .S_AXI_0_wvalid  (m_axi_wvalid),
    .S_AXI_0_wready  (m_axi_wready),
    .S_AXI_0_bresp   (m_axi_bresp),
    .S_AXI_0_bvalid  (m_axi_bvalid),
    .S_AXI_0_bready  (m_axi_bready),
    .S_AXI_0_araddr  (m_axi_araddr),
    .S_AXI_0_arvalid (m_axi_arvalid),
    .S_AXI_0_arready (m_axi_arready),
    .S_AXI_0_rdata   (m_axi_rdata),
    .S_AXI_0_rresp   (m_axi_rresp),
    .S_AXI_0_rvalid  (m_axi_rvalid),
    .S_AXI_0_rready  (m_axi_rready)
  );


  always #5 clk = ~clk;   //Clock instantiating


  task axi_write(input [14:0] addr, input [31:0] data);   //Write task
  begin
    @(posedge clk);
    m_axi_awaddr  <= addr;
    m_axi_awvalid <= 1;

    m_axi_wdata   <= data;
    m_axi_wstrb   <= 4'b1111;
    m_axi_wvalid  <= 1;

    m_axi_bready  <= 1;

    while (!(m_axi_awready && m_axi_wready))
      @(posedge clk);

    @(posedge clk);
    m_axi_awvalid <= 0;
    m_axi_wvalid  <= 0;

    // Wait for bvalid
    while (!m_axi_bvalid)
      @(posedge clk);

    @(posedge clk);
    m_axi_bready <= 0;

  end
  endtask

  task axi_read(input [14:0] addr);      //Read Task
  begin
    @(posedge clk);
    m_axi_araddr  <= addr;
    m_axi_arvalid <= 1;
    m_axi_rready  <= 1;

    // Wait for ARREADY
    while (!m_axi_arready)
      @(posedge clk);

    @(posedge clk);
    m_axi_arvalid <= 0;

    // Wait for RVALID
    while (!m_axi_rvalid)
      @(posedge clk);

    @(posedge clk);
    m_axi_rready <= 0;
  end
  endtask


  initial begin
    reset_n = 0;

    m_axi_awaddr = 0; 
    m_axi_awvalid = 0;
    m_axi_wdata  = 0; 
    m_axi_wvalid  = 0; 
    m_axi_wstrb = 0;
    m_axi_bready = 0;
    m_axi_araddr = 0; 
    m_axi_arvalid = 0;
    m_axi_rready = 0;

    #50;
    reset_n = 1;

    #20;

    // Single Write + Read
    axi_write(15'b000000000000100, 32'hA5A5A5A5);
    #20;
    axi_read(15'b000000000000100);

    #100;
    $finish;
  end

endmodule
