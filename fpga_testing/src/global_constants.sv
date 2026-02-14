`ifndef __GLOBAl_CONSTANTS__
`define __GLOBAl_CONSTANTS__

    localparam [31:0] SYS_FREQ_HZ = 100_000_000;
    localparam [5:0] WORD_SIZE = 32;
    localparam [5:0] MEM_ADDR_WIDTH = 12;
    localparam [9:0] FIFO_DEPTH = 512;
    localparam [5:0] FIFO_ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam [5:0] FILTER_DATA_WIDTH = 18;
    localparam [5:0] FIFO_DATA_WIDTH = 56;

    //---------------- Unused SRAM IO --------------//
    
    typedef struct packed{
        // Inputs
        logic [31:0] WENA;
        logic [31:0] DA;
        logic [2:0] EMAA;
        logic [2:0] EMAB;
        logic       TENA;
        logic       BENA;
        logic       TCENA;
        logic [31:0] TWENA;
        logic [11:0] TAA;
        logic [31:0] TDA;
        logic [31:0] TQA;
        logic       TENB;
        logic       BENB;
        logic       TCENB;
        logic [31:0] TWENB;
        logic [11:0] TAB;
        logic [31:0] TDB;
        logic [31:0] TQB;
        logic       GWENA;
        logic       TGWENA;
        logic       TGWENB;
        logic       RETN;
    }mem_4096_unused_in_t;

    typedef struct packed{
        // Outputs
        logic       CENYA;
        logic [31:0] WENYA;
        logic [11:0] AYA;
        logic [31:0] DYA;
        logic       CENYB;
        logic [31:0] WENYB;
        logic [11:0] AYB;
        logic [31:0] DYB;
        logic       GWENYA;
        logic       GWENYB;    
    }mem_4096_unused_out_t;

    localparam int MEM_4096_UIN_WIDTH  = 296;
    localparam int MEM_4096_UOUT_WIDTH = 156;

    typedef struct packed{
        // Outputs
        logic       CENYA;
        logic       WENYA;
        logic [8:0] AYA;
        logic [55:0] DYA;
        logic       CENYB;
        logic       WENYB;
        logic [8:0] AYB;
        logic [55:0] DYB;
        logic [55:0] QA;
    }mem0_512_unused_out_t;


    typedef struct packed{
        // Inputs
        logic        WENB;
        logic [55:0] DB;
        logic [2:0] EMAA;
        logic [2:0] EMAB;
        logic       TENA;
        logic       BENA;
        logic       TCENA;
        logic       TWENA;
        logic [8:0] TAA;
        logic [55:0] TDA;
        logic [55:0] TQA;
        logic       TENB;
        logic       BENB;
        logic       TCENB;
        logic       TWENB;
        logic [8:0] TAB;
        logic [55:0] TDB;
        logic [55:0] TQB;
        logic       RETN;
    }mem0_512_unused_in_t;


    typedef struct packed{
        // Outputs
        logic       CENYA;
        logic       WENYA;
        logic [8:0] AYA;
        logic [55:0] DYA;
        logic       CENYB;
        logic       WENYB;
        logic [8:0] AYB;
        logic [55:0] DYB;
        logic [55:0] QB;
    }mem1_512_unused_out_t;


    typedef struct packed{
        // Inputs
        logic       WENA;
        logic [55:0] DA;
        logic [2:0] EMAA;
        logic [2:0] EMAB;
        logic       TENA;
        logic       BENA;
        logic       TCENA;
        logic       TWENA;
        logic [8:0] TAA;
        logic [55:0] TDA;
        logic [55:0] TQA;
        logic       TENB;
        logic       BENB;
        logic       TCENB;
        logic       TWENB;
        logic [8:0] TAB;
        logic [55:0] TDB;
        logic [55:0] TQB;
        logic  RETN;
    }mem1_512_unused_in_t;

    localparam int MEM_512_UIN_WIDTH  = 314;
    localparam int MEM_512_UOUT_WIDTH = 190;

    typedef struct packed{
        // Inputs
        logic [2:0]  EMAA;
        logic [2:0]  EMAB;
        logic        TENA;
        logic        BENA;
        logic        TCENA;
        logic        TWENA;
        logic [8:0]  TAA;
        logic [55:0] TDA;
        logic [55:0] TQA;
        logic        TENB;
        logic        BENB;
        logic        TCENB;
        logic        TWENB;
        logic [8:0]  TAB;
        logic [55:0] TDB;
        logic [55:0] TQB;
        logic        RETN;
    } tiles_mem_512_unused_in_t;

    typedef struct packed{
        // Outputs
        logic        CENYA;
        logic        WENYA;
        logic [8:0]  AYA;
        logic [55:0] DYA;
        logic        CENYB;
        logic        WENYB;
        logic [8:0]  AYB;
        logic [55:0] DYB;
    } tiles_mem_512_unused_out_t;

    localparam int TILES_MEM_512_UIN_WIDTH  = 257;
    localparam int TILES_MEM_512_UOUT_WIDTH = 134;


`endif

