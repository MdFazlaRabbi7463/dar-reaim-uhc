test_that("parse_bdt strips Indian-style digit grouping correctly", {
  expect_equal(parse_bdt("8,87,672"), 887672)
  expect_equal(parse_bdt("0"), 0)
  expect_equal(parse_bdt("1,05,000"), 105000)
})

test_that("parse_ddmmyyyy returns NA for blank strings, not an error", {
  expect_true(is.na(parse_ddmmyyyy("")))
  expect_equal(parse_ddmmyyyy("10/09/2020"), as.Date("2020-09-10"))
})

test_that("clean_dar_register splits the asset tag/code/name field correctly", {
  raw <- tibble::tibble(
    sl = "1",
    facility = "Abhoynagar Upazila Health Complex",
    equipment = "X-ray Machine",
    asset_tag_code_name = "EQBD11701 MH01698 X-Ray Machine- C-Arm",
    department_unit_location = "Radiology and Imaging",
    date_of_acceptance_receipt_installation =
      "Acquisition: 10/09/2020 Receipt: 22/01/2020 Installation: 10/09/2020",
    present_status_last_date_of_warranty = "Functional 10/09/2025",
    supplier_manufacturer_product_serial_no = "M/s Ahmed Enterprise",
    brand_model = "Nova JP200A",
    purchase_value_bdt_procuring_entity = "8,87,672 CMSD",
    rate_of_depreciation_percent = "20",
    country_of_origin_source_of_fund = "China GOB-Rev",
    maintenance_schedule = "(N/A)",
    life_span_approx_year = "5",
    salvage_value = "0",
    remarks = NA_character_
  )

  clean <- clean_dar_register(raw)

  expect_equal(clean$asset_tag, "EQBD11701")
  expect_equal(clean$mh_code, "MH01698")
  expect_equal(clean$asset_name, "X-Ray Machine- C-Arm")
  expect_equal(clean$acquisition_date, as.Date("2020-09-10"))
  expect_equal(as.character(clean$present_status), "Functional")
  expect_equal(clean$warranty_end_date, as.Date("2025-09-10"))
  expect_equal(clean$purchase_value_bdt, 887672)
  expect_equal(clean$procuring_entity, "CMSD")
  expect_true(is.na(clean$maintenance_schedule))
})

test_that("country/source-of-fund split handles a comma-containing country name", {
  raw <- tibble::tibble(
    sl = "1", facility = "X", equipment = "ECG Machine",
    asset_tag_code_name = "EQBD1 MH1 Device",
    department_unit_location = "Dept",
    date_of_acceptance_receipt_installation =
      "Acquisition: 01/01/2020 Receipt: 01/01/2020 Installation: 01/01/2020",
    present_status_last_date_of_warranty = "Functional 01/01/2025",
    supplier_manufacturer_product_serial_no = "S",
    brand_model = "B",
    purchase_value_bdt_procuring_entity = "1,000 CMSD",
    rate_of_depreciation_percent = "20",
    country_of_origin_source_of_fund = "Korea, Republic of GOB-Rev",
    maintenance_schedule = "Yearly",
    life_span_approx_year = "5",
    salvage_value = "0",
    remarks = NA_character_
  )

  clean <- clean_dar_register(raw)

  expect_equal(clean$country_of_origin, "Korea, Republic of")
  expect_equal(clean$source_of_fund, "GOB-Rev")
})

test_that("condemn-able status with no trailing warranty date parses status only", {
  raw <- tibble::tibble(
    sl = "1", facility = "X", equipment = "X-ray Machine",
    asset_tag_code_name = "EQBD1 MH1 Device",
    department_unit_location = "Dept",
    date_of_acceptance_receipt_installation =
      "Acquisition:  Receipt: 12/01/2020 Installation: ",
    present_status_last_date_of_warranty = "Not Installed",
    supplier_manufacturer_product_serial_no = "S",
    brand_model = "B",
    purchase_value_bdt_procuring_entity = "0 CMSD",
    rate_of_depreciation_percent = "20",
    country_of_origin_source_of_fund = NA_character_,
    maintenance_schedule = "(N/A)",
    life_span_approx_year = "5",
    salvage_value = "0",
    remarks = NA_character_
  )

  clean <- clean_dar_register(raw)

  expect_equal(as.character(clean$present_status), "Not Installed")
  expect_true(is.na(clean$warranty_end_date))
  expect_true(is.na(clean$acquisition_date))
  expect_equal(clean$receipt_date, as.Date("2020-01-12"))
})

test_that("DAR_FUND_CODES and DAR_FUND_CODES_ESCAPED stay in sync", {
  # Tripwire: if someone adds a new fund-source code to one vector and
  # forgets the other, this fails loudly instead of silently breaking
  # country/fund parsing for that new code.
  expect_equal(length(DAR_FUND_CODES), length(DAR_FUND_CODES_ESCAPED))
})

test_that("country/source-of-fund split handles parenthesis-containing fund codes", {
  raw <- tibble::tibble(
    sl = "1", facility = "X", equipment = "ECG Machine",
    asset_tag_code_name = "EQBD1 MH1 Device",
    department_unit_location = "Dept",
    date_of_acceptance_receipt_installation =
      "Acquisition: 01/01/2020 Receipt: 01/01/2020 Installation: 01/01/2020",
    present_status_last_date_of_warranty = "Functional 01/01/2025",
    supplier_manufacturer_product_serial_no = "S",
    brand_model = "B",
    purchase_value_bdt_procuring_entity = "1,000 CMSD",
    rate_of_depreciation_percent = "20",
    country_of_origin_source_of_fund = "Bangladesh RPA(JICA)",
    maintenance_schedule = "Yearly",
    life_span_approx_year = "5",
    salvage_value = "0",
    remarks = NA_character_
  )

  clean <- clean_dar_register(raw)

  expect_equal(clean$country_of_origin, "Bangladesh")
  expect_equal(clean$source_of_fund, "RPA(JICA)")
})

test_that("check_unparsed flags implausible life span and zero purchase value", {
  raw <- tibble::tibble(
    sl = c("1", "2"),
    facility = c("X", "X"),
    equipment = c("A", "B"),
    asset_tag_code_name = c("EQBD1 MH1 Device1", "EQBD2 MH2 Device2"),
    department_unit_location = c("Dept", "Dept"),
    date_of_acceptance_receipt_installation = rep(
      "Acquisition: 01/01/2020 Receipt: 01/01/2020 Installation: 01/01/2020", 2
    ),
    present_status_last_date_of_warranty = c("Functional 01/01/2025", "Functional 01/01/2025"),
    supplier_manufacturer_product_serial_no = c("S", "S"),
    brand_model = c("B", "B"),
    purchase_value_bdt_procuring_entity = c("0 CMSD", "1,000 CMSD"),
    rate_of_depreciation_percent = c("20", "20"),
    country_of_origin_source_of_fund = c("China GOB-Rev", "China GOB-Rev"),
    maintenance_schedule = c("(N/A)", "(N/A)"),
    life_span_approx_year = c("5", "19935"),
    salvage_value = c("0", "0"),
    remarks = c(NA_character_, NA_character_)
  )

  clean <- clean_dar_register(raw)
  flags <- check_unparsed(clean)

  expect_true("zero_purchase_value" %in% flags$flag)
  expect_true("implausible_life_span" %in% flags$flag)
})
