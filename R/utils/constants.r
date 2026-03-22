box::use(
  tibble[tibble],
  dplyr[bind_rows]
)

instrument_catalog <- bind_rows(
  tibble(
    symbol = "AAPL",
    name = "Apple Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "MSFT",
    name = "Microsoft Corp.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "NVDA",
    name = "NVIDIA Corp.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "AMZN",
    name = "Amazon.com Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "GOOGL",
    name = "Alphabet Inc. Class A",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "META",
    name = "Meta Platforms Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "TSLA",
    name = "Tesla Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "NFLX",
    name = "Netflix Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "AMD",
    name = "Advanced Micro Devices Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "ADBE",
    name = "Adobe Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "AVGO",
    name = "Broadcom Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "QCOM",
    name = "QUALCOMM Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "CSCO",
    name = "Cisco Systems Inc.",
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "KO",
    name = "Coca-Cola Co.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "JPM",
    name = "JPMorgan Chase & Co.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "XOM",
    name = "Exxon Mobil Corp.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "WMT",
    name = "Walmart Inc.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "NKE",
    name = "Nike Inc.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "TM",
    name = "Toyota Motor Corp. ADR",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "BAC",
    name = "Bank of America Corp.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "V",
    name = "Visa Inc.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "PG",
    name = "Procter & Gamble Co.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "HD",
    name = "Home Depot Inc.",
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    currency = "USD"
  ),
  tibble(
    symbol = "VOD.L",
    name = "Vodafone Group Plc",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "SHEL.L",
    name = "Shell PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "HSBA.L",
    name = "HSBC Holdings PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "ULVR.L",
    name = "Unilever PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "BP.L",
    name = "BP PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "AZN.L",
    name = "AstraZeneca PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "GSK.L",
    name = "GSK PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "RR.L",
    name = "Rolls-Royce Holdings PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "BATS.L",
    name = "British American Tobacco PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "BARC.L",
    name = "Barclays PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "REL.L",
    name = "RELX PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "NG.L",
    name = "National Grid PLC",
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    currency = "GBP"
  ),
  tibble(
    symbol = "SHOP.TO",
    name = "Shopify Inc.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "RY.TO",
    name = "Royal Bank of Canada",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "ENB.TO",
    name = "Enbridge Inc.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "TD.TO",
    name = "Toronto-Dominion Bank",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "BNS.TO",
    name = "Bank of Nova Scotia",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "SU.TO",
    name = "Suncor Energy Inc.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "CNR.TO",
    name = "Canadian National Railway Co.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "BCE.TO",
    name = "BCE Inc.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "CNQ.TO",
    name = "Canadian Natural Resources Ltd.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "CM.TO",
    name = "Canadian Imperial Bank of Commerce",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "TRP.TO",
    name = "TC Energy Corp.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "BAM.TO",
    name = "Brookfield Asset Management Ltd.",
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    currency = "CAD"
  ),
  tibble(
    symbol = "SAP.DE",
    name = "SAP SE",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "BMW.DE",
    name = "BMW AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "SIE.DE",
    name = "Siemens AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "ALV.DE",
    name = "Allianz SE",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "MBG.DE",
    name = "Mercedes-Benz Group AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "DTE.DE",
    name = "Deutsche Telekom AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "IFX.DE",
    name = "Infineon Technologies AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "BAS.DE",
    name = "BASF SE",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "ADS.DE",
    name = "adidas AG",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "VOW3.DE",
    name = "Volkswagen AG Pref.",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "MUV2.DE",
    name = "Munich Re",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "EOAN.DE",
    name = "E.ON SE",
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    currency = "EUR"
  ),
  tibble(
    symbol = "PETR4.SA",
    name = "Petroleo Brasileiro SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "VALE3.SA",
    name = "Vale SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "ITUB4.SA",
    name = "Itau Unibanco Holding SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "BBAS3.SA",
    name = "Banco do Brasil SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "BBDC4.SA",
    name = "Banco Bradesco SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "ABEV3.SA",
    name = "Ambev SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "WEGE3.SA",
    name = "WEG SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "RENT3.SA",
    name = "Localiza Rent a Car SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "B3SA3.SA",
    name = "B3 SA Brasil Bolsa Balcao",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "EGIE3.SA",
    name = "Engie Brasil Energia SA",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "KLBN11.SA",
    name = "Klabin SA Units",
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    currency = "BRL"
  ),
  tibble(
    symbol = "ECOPETROL.CL",
    name = "Ecopetrol SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "BVC.CL",
    name = "Bolsa de Valores de Colombia SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "ISA.CL",
    name = "Interconexion Electrica SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "CEMARGOS.CL",
    name = "Cementos Argos SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "PFCEMARGOS.CL",
    name = "Cementos Argos SA Pref.",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "GRUPOARGOS.CL",
    name = "Grupo Argos SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "CELSIA.CL",
    name = "Celsia SA ESP",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "NUTRESA.CL",
    name = "Grupo Nutresa SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "GEB.CL",
    name = "Grupo Energia Bogota SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "PFGRUPSURA.CL",
    name = "Grupo de Inversiones Suramericana SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "GRUPOSURA.CL",
    name = "Grupo de Inversiones Suramericana SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "BHI.CL",
    name = "BAC Holding International Corp.",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "PFAVAL.CL",
    name = "Grupo Aval Acciones y Valores SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "GRUPOAVAL.CL",
    name = "Grupo Aval Acciones y Valores SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "BOGOTA.CL",
    name = "Banco de Bogota SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "PFCIBEST.CL",
    name = "Grupo Cibest SA Pref.",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "CIBEST.CL",
    name = "Grupo Cibest SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "MINEROS.CL",
    name = "Mineros SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "EXITO.CL",
    name = "Almacen Exito SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "CORFICOLCF.CL",
    name = "Corficolombiana SA",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "ETB.CL",
    name = "Empresa de Telecomunicaciones de Bogota SA ESP",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "PROMIGAS.CL",
    name = "Promigas SA ESP",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "CNEC.CL",
    name = "Canacol Energy Ltd.",
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    currency = "COP"
  ),
  tibble(
    symbol = "7203.T",
    name = "Toyota Motor Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "6758.T",
    name = "Sony Group Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "7974.T",
    name = "Nintendo Co. Ltd.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "9984.T",
    name = "SoftBank Group Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "9432.T",
    name = "Nippon Telegraph and Telephone Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "8306.T",
    name = "Mitsubishi UFJ Financial Group Inc.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "6861.T",
    name = "Keyence Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "8035.T",
    name = "Tokyo Electron Ltd.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "8058.T",
    name = "Mitsubishi Corp.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "9983.T",
    name = "Fast Retailing Co. Ltd.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "4063.T",
    name = "Shin-Etsu Chemical Co. Ltd.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  ),
  tibble(
    symbol = "6501.T",
    name = "Hitachi Ltd.",
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    currency = "JPY"
  )
)

exchange_catalog <- bind_rows(
  tibble(
    exchange = "NYSE",
    mic = "XNYS",
    timezone = "America/New_York",
    open_time = "09:30",
    close_time = "16:00",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "NYSE"
  ),
  tibble(
    exchange = "NASDAQ",
    mic = "XNAS",
    timezone = "America/New_York",
    open_time = "09:30",
    close_time = "16:00",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "NYSE"
  ),
  tibble(
    exchange = "LSE",
    mic = "XLON",
    timezone = "Europe/London",
    open_time = "08:00",
    close_time = "16:30",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "LONDON"
  ),
  tibble(
    exchange = "TSX",
    mic = "XTSE",
    timezone = "America/Toronto",
    open_time = "09:30",
    close_time = "16:00",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "TSX"
  ),
  tibble(
    exchange = "XETRA",
    mic = "XETR",
    timezone = "Europe/Berlin",
    open_time = "09:00",
    close_time = "17:30",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "XETRA_MANUAL"
  ),
  tibble(
    exchange = "B3",
    mic = "BVMF",
    timezone = "America/Sao_Paulo",
    open_time = "10:00",
    close_time = "17:00",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "B3_MANUAL"
  ),
  tibble(
    exchange = "BVC",
    mic = "XBOG",
    timezone = "America/Bogota",
    open_time = "09:30",
    close_time = "15:55",
    break_start = NA_character_,
    break_end = NA_character_,
    open_time_dst = "08:30",
    close_time_dst = "14:55",
    dst_reference_timezone = "America/New_York",
    holiday_calendar = "COLOMBIA_MANUAL"
  ),
  tibble(
    exchange = "TSE",
    mic = "XTKS",
    timezone = "Asia/Tokyo",
    open_time = "09:00",
    close_time = "15:30",
    break_start = "11:30",
    break_end = "12:30",
    open_time_dst = NA_character_,
    close_time_dst = NA_character_,
    dst_reference_timezone = NA_character_,
    holiday_calendar = "JPX_MANUAL"
  )
)

default_symbols <- character()
