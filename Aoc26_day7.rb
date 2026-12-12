#!/usr/bin/env ruby
# encoding: UTF-8

require 'fox16'
include Fox

class MboxViewerTabs < FXMainWindow
  def initialize(app)
    @version = "0.0.1"
	super(app, "AoC 2026 - " + @version, opts: DECOR_ALL, x: 0, y: 60, width: 1880, height: 980)
    
    mybfont = FXFont.new(app, "Helvetica", 12, FONTWEIGHT_BOLD, FONTENCODING_DEFAULT)
    mynfont = FXFont.new(app, "Helvetica", 12, FONTWEIGHT_NORMAL, FONTENCODING_DEFAULT)
    mysfont = FXFont.new(app, "Arial", 12, FONTWEIGHT_NORMAL, FONTENCODING_DEFAULT)
    
	menubar = FXMenuBar.new(self, LAYOUT_FILL_X)
	file_menu_pane = FXMenuPane.new(self)
	FXMenuTitle.new(menubar, "Extra", nil, file_menu_pane)

	exit_item = FXMenuCommand.new(file_menu_pane, "Exit\tEsc")
	exit_item.connect(SEL_COMMAND) do
		hide if respond_to?(:hide)
		app.exit if app && app.respond_to?(:exit)
	end
    
    @container = []
    
    vframe = FXVerticalFrame.new(self, LAYOUT_FILL_X | LAYOUT_FILL_Y | FRAME_SUNKEN | FRAME_THICK)

    # --- Tables Section --------------
     tab_titles = ["AoC2026"]

    box = FXGroupBox.new(vframe, "", GROUPBOX_NORMAL | LAYOUT_FILL_X | FRAME_RIDGE)
    horiz = FXHorizontalFrame.new(box, LAYOUT_FILL_X)
    horiz2 = FXHorizontalFrame.new(box, LAYOUT_FILL_X)
     
 	# --- Read AoC Day 7 -----------------
    occ = FXButton.new(horiz, "AoC7a")
    occ.connect(SEL_COMMAND) { do_aoc_7a(0, "SHOVEL") }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz, "AoC7b")
    ocd.connect(SEL_COMMAND) { do_aoc_7b(0, "X") }
    ocd.font = mynfont
	
    # --- General -------------------
    @message = FXLabel.new(horiz2, "--Message--")
    
    # --- TabBook ---
    tabbook = FXTabBook.new(vframe, nil, 0, LAYOUT_FILL_X | LAYOUT_FILL_Y)
	
    @tables = []
    @all_data = []
   
    1.times do |i|
      tab = FXTabItem.new(tabbook, "#{tab_titles[i]}")
      tab.font = mynfont
      frame = FXVerticalFrame.new(tabbook, LAYOUT_FILL_X | LAYOUT_FILL_Y)

      # Table scroll window
      scroll_window = FXScrollWindow.new(frame, LAYOUT_FILL_X | LAYOUT_FILL_Y)
      table = FXTable.new(scroll_window, opts: TABLE_COL_SIZABLE | TABLE_ROW_SIZABLE | LAYOUT_FILL_X | LAYOUT_FILL_Y)
      table.font = mysfont
      table.columnHeader.font = mysfont
	  table.rowHeaderWidth = 25
      @tables << table
      @all_data << []

    end
  end

  # =========D A Y 7a =========== 
  def do_aoc_7a(tab_index, seek)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	subjectlist = []
	reshash = {}
	varhash = {}

	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = prep_shovel_entry(item)
			if entry[1] == "at"
				parts = entry[2].split(",")
				reshash[entry[0]] = [parts[0].to_i, parts[1].to_i]
			else
				varhash[entry[0]] = [entry[1], entry[2],entry[3]]
			end
		end	
	end
	
	round = 0
	maxrounds = 100
	found = true
	while found and varhash.length() > 0
		round += 1
		puts round.to_s + " varhash entries: " + varhash.length().to_s
		keys = varhash.keys
		found = false
		
		keys.each do |key|
			value = varhash[key]
			if value[0] == "between"
				if reshash.key?(value[1]) and reshash.key?(value[2])
					p = reshash[value[1]]
					q = reshash[value[2]]
					r0 = (p[0]+q[0])/2
					r1 = (p[1]+q[1])/2
					reshash[key] = [r0,r1]
					varhash.delete(key)
					found = true
				end
			elsif value[0] == "from"
				if reshash.key?(value[2])
					p = reshash[value[2]]
					parts = value[1].split(",")
					q0 = parts[0].to_i
					q1 = parts[1].to_i
					r0 = p[0] + q0
					r1 = p[1] + q1
					reshash[key] = [r0,r1]
					varhash.delete(key)
					found = true
				end
			end
		end
		if reshash.key?(seek)
			break
		end
		if round > maxrounds
			break
		end
	end

	if round > maxrounds
		outfile = File.join(directory, "determined_aoc7.csv")
		file = File.open(outfile, "w")
	end
	
	sorted = reshash.sort_by(&:first).to_h
	sorted.each do |key, value|
		subjectlist.push([key, value.join(","), value.length()])
		if round > maxrounds
			file.puts(key + ";" + value.join(";"))
		end
	end
	
	if round > maxrounds
		file.close
	end
	result = reshash[seek]
	
	if round > maxrounds
		@message.text = "not found"
	else
		@message.text =  seek + "=" + result[0].to_s + "," + result[1].to_s
	end
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["entry", "pos"])
	
	populate_strings(subjectlist, table, "right", 2)
  end

 # =========D A Y 7b =========== 
  def do_aoc_7b(tab_index, seek)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	subjectlist = []
	vars = {} # list of all vars
	v = 0
	reshash = {}
	varhash = {}
	eqhash = {}

    # determined by running picat on the input file generated below
	ignore = ["DWNT","RJPHQN","WTW","QTPQ","FDQTQD","NTT","CQFDJ","VNVW","QGKVH","DRTCST","SHRKSQ","FDVFM",
	"DVKPR","DT","PQGTCC","FJDP","WMPMJK","NQPM","HD","BWQV","FGCS","BPG","WBVP","DGRGQ","RSTVCV","DHKNV",
	"RGSR","VCK","VHBPC","TGDHJ","CRTSWN","KJ",
	"BMDBJF","FNCB","CJDST","KGM","QHCHMS","SQFS","GWQDR","FFT","GWB","FFDPQW","DKFDN"
	]


	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = prep_shovel_entry(item)
			if entry[1] == "at"
				parts = entry[2].split(",")
				reshash[entry[0]] = [parts[0].to_i, parts[1].to_i]
			else
				v += 1
				varhash[v] = entry
			end
		end	
	end
	
	round = 0
	maxrounds = 50
	found = true
	while found and varhash.length() > 0
		round += 1
		subjectlist.push([round.to_s,varhash.length().to_s])
		keys = varhash.keys
		found = false
		
		keys.each do |key|
			value = varhash[key]
			left = value[0]
			op = value[1]
			arg1 = value[2]
			arg2 = value[3]
			if op == "between"
				if reshash.key?(arg1) and reshash.key?(arg2)
					p = reshash[arg1]
					q = reshash[arg2]
					r0 = (p[0]+q[0])/2
					r1 = (p[1]+q[1])/2
					reshash[left] = [r0,r1]
					varhash.delete(key)
					found = true
				elsif reshash.key?(left) and reshash.key?(arg2)
					p = reshash[left]
					q = reshash[arg2]
					r0 = 2*p[0]-q[0]
					r1 = 2*p[1]-q[1]
					reshash[arg1] = [r0,r1]
					varhash.delete(key)
					found = true
				elsif reshash.key?(left) and reshash.key?(arg1)
					p = reshash[left]
					q = reshash[arg1]
					r0 = 2*p[0]-q[0]
					r1 = 2*p[1]-q[1]
					reshash[arg2] = [r0,r1]
					varhash.delete(key)
					found = true
				end
			elsif value[1] == "from"
				if reshash.key?(arg2)
					p = reshash[arg2]
					parts = arg1.split(",")
					q0 = parts[0].to_i
					q1 = parts[1].to_i
					r0 = p[0] + q0
					r1 = p[1] + q1
					reshash[left] = [r0,r1]
					varhash.delete(key)
					found = true
				elsif reshash.key?(left)
					p = reshash[left]
					parts = arg1.split(",")
					q0 = parts[0].to_i
					q1 = parts[1].to_i
					r0 = p[0] - q0
					r1 = p[1] - q1
					reshash[arg2] = [r0,r1]
					varhash.delete(key)
					found = true
				end
			end
		end

	end

	write_picat_code(varhash, ignore, reshash, directory, "aoc7bx.pi", "aoc7by.pi")
	write_smt_lib2_code(varhash, ignore, reshash, directory, "aoc7bx.smt2", "aoc7by.smt2")

	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["round", "entries"])
	populate_strings(subjectlist, table, "right", 2)
  end

  def subst_entry(entry, reshash)
	left = entry[0]
	op = entry[1]
	arg1 = entry[2]
	arg2 = entry[3]
	if reshash.include?(left)
		left = reshash[left].join(",")
	end
	if reshash.include?(arg2)
		arg2 = reshash[arg2].join(",")
	end
	if op == "between" and reshash.include?(arg1)
		arg1 = reshash[arg1].join(",")
	end
	[left, op, arg1, arg2]
  end
		
  def dont_ignore(ignore, entry)
	result = true
	op = entry[1]
	left = entry[0]
	if ignore.include?(left) 
		return false
	end
	arg2 = entry[3]
	if op == "from"
		if ignore.include?(arg2)
			return false
		end
	elsif op == "between"
		arg1 = entry[2]
		if ignore.include?(arg2) or ignore.include?(arg1)
			return false
		end
	end
	result
  end
  
  def prep_shovel_entry(item)
	result = []
     #prepare
	entry = item.gsub(" is", "")
	entry = entry.gsub(" and", "")
	parts = entry.split(" ")
	op = parts[1]
	if op == "between"
		result = parts
	elsif op == "at"
		result = parts
	elsif parts[2] == "from"
		result = [parts[0], "from", parts[1], parts[3]]
	else
		puts "<<<<< undefined entry>>>>> " + item + ":" + entry
	end
	result
  end
  
  def entry_to_picat_code(entry, idx)
	code = ""
	left = entry[0]
	op = entry[1]
	arg1 = entry[2]
	arg2 = entry[3]
	if op == "from"
		parts2 = arg1.split(",")
		
		if left.include?(",")
			parts0 =left.split(",")
			left = parts0[idx]
		end
		
		if arg2.include?(",")
			parts3 =arg2.split(",")
			arg2 = parts3[idx]
		end
		 
		code = left + " #= " + parts2[idx] + " + " + arg2 + ","
	elsif entry[1] == "between"
		if left.include?(",")
			parts0 =left.split(",")
			left = parts0[idx]
		end
		if arg1.include?(",")
			parts2 =arg1.split(",")
			arg1 = parts2[idx]
		end
		if arg2.include?(",")
			parts3 =arg2.split(",")
			arg2 = parts3[idx]
		end
		code = "2 * " + left + " #= " + arg1 + " + " + arg2 + ","
	end
	code
  end
 
  def entry_to_smt_lib2(entry, idx)
	code = ""
	left = entry[0]
	op = entry[1]
	arg1 = entry[2]
	arg2 = entry[3]
	
	if op == "from"
		parts2 = arg1.split(",")
		arg1 = parts2[idx]
		arg1 = substsign(arg1)
		
		if left.include?(",")
			parts0 =left.split(",")
			left = parts0[idx]
			left = substsign(left)
		end
		
		if arg2.include?(",")
			parts3 =arg2.split(",")
			arg2 = parts3[idx]
			arg2 = substsign(arg2)
		end
		 
		code = "(assert (= " + left + "(+ " + arg1 + " " + arg2 + ")))"
	elsif entry[1] == "between"
		if left.include?(",")
			parts0 =left.split(",")
			left = parts0[idx]
			left = substsign(left)
		end
		if arg1.include?(",")
			parts2 =arg1.split(",")
			arg1 = parts2[idx]
			arg1 = substsign(arg1)
		end
		if arg2.include?(",")
			parts3 =arg2.split(",")
			arg2 = parts3[idx]
			arg2 = substsign(arg2)
		end
		code = "(assert (=  (* 2 " + left + ") (+ " + arg1 + " " + arg2 + ")))"
	end
	code
  end
 
 def substsign(text)
	result = text.strip
	if result.start_with?("+")
		result = result.gsub("+", "")
	elsif result.start_with?("-")
		result = result.gsub("-", "")
		result = "(- " + result + ")"
	end
	result
  end
 
  # find A = B|C and D = B|C
  def find_equals_between1(varhash)
	eqhash = {}
  	varhash.each do |key,value|
		left = value[0]
		op = value[1]
		arg1 = value[2]
		arg2 = value[3]
		if op == "between"
			#make key
			k = arg1 + "," + arg2
			if arg1 > arg2
				k = arg2 + "," + arg1
			end
			if eqhash.key?(k)
				old = eqhash[k]
				old.push(left)
				eqhash[k] = old
			else
				eqhash[k] = [left]
			end
		end
	end
	eqhash
  end
  
  def find_equals_between2(varhash)
	eqhash = {}
 	# find A=B|C, A=B|D
	varhash.each do |key,value|
		left = value[0]
		op = value[1]
		arg1 = value[2]
		arg2 = value[3]
		if op == "between"
			#make key
			k = left + "," + arg1
			if left > arg1
				k = arg1 + "," + left
			end
			if eqhash.key?(k)
				old = eqhash[k]
				old.push(arg2)
				eqhash[k] = old
			else
				eqhash[k] = [arg2]
			end
		end
	end
	eqhash
  end
  
    # find A = B|C and A = D|C
  def find_equals_between3(varhash)
	eqhash = {}
  	varhash.each do |key,value|
		left = value[0]
		op = value[1]
		arg1 = value[2]
		arg2 = value[3]
		if op == "between"
			#make key
			k = left + "," + arg2
			if left > arg2
				k = arg2 + "," + left
			end
			if eqhash.key?(k)
				old = eqhash[k]
				old.push(arg1)
				eqhash[k] = old
			else
				eqhash[k] = [arg1]
			end
		end
	end
	eqhash
  end
  
  # identify all from entries and get equals
  # find A= x from C, A=x from D
  def find_equals_from1(varhash)
	eqhash = {}
  	varhash.each do |key,value|
		left = value[0]
		op = value[1]
		arg1 = value[2]
		arg2 = value[3]
		if op == "from"
			#make key
			k = left + "," + arg1
			if eqhash.key?(k)
				old = eqhash[k]
				old.push(arg2)
				eqhash[k] = old
			else
				eqhash[k] = [arg2]
			end
		end
	end
    eqhash
  end
  
    # identify all from entries and get equals
  # find A= x from C, B=x from C
  def find_equals_from2(varhash)
	eqhash = {}
  	varhash.each do |key,value|
		left = value[0]
		op = value[1]
		arg1 = value[2]
		arg2 = value[3]
		if op == "from"
			#make key
			k = arg2 + "," + arg1
			if eqhash.key?(k)
				old = eqhash[k]
				old.push(left)
				eqhash[k] = old
			else
				eqhash[k] = [left]
			end
		end
	end
    eqhash
  end
  
  def write_picat_code(varhash, ignore, reshash, directory, filename1, filename2)
 	# coding... the variables
 	vars = {}
	prog1 = ["import cp.", "", "main =>"]
	prog2 = ["import cp.", "", "main =>"]
	varhash.each do |key,entry| 
		if dont_ignore(ignore, entry)
			sentry = subst_entry(entry, reshash)
			code1 = entry_to_picat_code(sentry, 0)
			prog1.push(code1)
			code2 = entry_to_picat_code(sentry, 1)
			prog2.push(code2)
			left = sentry[0]
			arg1 = sentry[2]
			arg2 = sentry[3]
			
			if !left.include?(",")
				vars[left] == 1
			end

			if !arg1.include?(",")
				vars[arg1] == 1
			end

			if !arg2.include?(",")
				vars[arg2] == 1
			end
		end
	end	
	
	prog1.push("solve([" + vars.keys.join(",") + "]),")
	prog2.push("solve([" + vars.keys.join(",") + "]),")
	prog1.push("writeln(SHOVEL),")
	prog2.push("writeln(SHOVEL),")
	prog1.push("writeln(X).")
	prog2.push("writeln(X).")

	outfile = File.join(directory, "aoc7bx.pi")
	file1 = File.open(outfile, "w")
	prog1.each do |line|
		file1.puts(line)
	end
	file1.close
	
	outfile = File.join(directory, "aoc7by.pi")
	file1 = File.open(outfile, "w")
		prog2.each do |line|
		file1.puts(line)
	end
	file1.close
  end
  
  def write_smt_lib2_code(varhash, ignore, reshash, directory, filename1, filename2)
	vars = {}
	prog1a = ["(set-logic QF_LIA)","(set-option :produce-models true)" ]
	prog2a = ["(set-logic QF_LIA)","(set-option :produce-models true)" ]

	prog1 = []
	prog2 = []
	
	# coding... the variables
	varhash.each do |key,entry| 
		if dont_ignore(ignore, entry)
			sentry = subst_entry(entry, reshash)
			code1 = entry_to_smt_lib2(sentry, 0)
			prog1.push(code1)
			code2 = entry_to_smt_lib2(sentry, 1)
			prog2.push(code2)
			left = sentry[0]
			arg1 = sentry[2]
			arg2 = sentry[3]
			
			if !left.include?(",")
				vars[left] = 1
			end

			if !arg1.include?(",")
				vars[arg1] = 1
			end

			if !arg2.include?(",")
				vars[arg2] = 1
			end
		end
	end	
	
	vars.each do |key,value|
		prog1a.push("(declare-const " + key + " Int)")
		prog2a.push("(declare-const " + key + " Int)")
	end
	
	prog1.push("(check-sat)")
	prog1.push("(get-value (X))")
	prog1.push("(exit)")

	prog2.push("(check-sat)")
	prog2.push("(get-value (X))")
	prog2.push("(exit)")

	outfile = File.join(directory, filename1)
	file1 = File.open(outfile, "w")
	prog1a.each do |line|
		file1.puts(line)
	end
	prog1.each do |line|
		file1.puts(line)
	end
	file1.close
	
	outfile = File.join(directory, filename2)
	file1 = File.open(outfile, "w")
	prog2a.each do |line|
		file1.puts(line)
	end
	prog2.each do |line|
		file1.puts(line)
	end
	file1.close
  end	

  # ---------------- Populate Table ----------------
  def populate_strings(list, table, justify, len)
	headers = table.instance_variable_get(:@headers)
	cols = headers.size
    table.setTableSize(list.size, cols)
    table.setColumnHeaderHeight(30)
    table.setRowHeaderWidth(80)
    headers.each_with_index { |h, c| table.setColumnText(c, h.to_s) }
    
    r = -1
    list.each  do |l|
		r = r + 1
		col0 = l[0].to_s
		table.setItemText(r, 0, col0)
		 if len > 1
			col1 = l[1].to_s
			table.setItemText(r, 1, col1)
		 end
		 
		if len > 2
			col2 = l[2].to_s
			table.setItemText(r, 2, col2)
		end
		
		table.setRowHeight(r, 40)
		 table.setRowText(r, (r+1).to_s)
		if justify == "left"
			table.setItemJustify(r,0, FXTableItem::LEFT)
		end
	end
	
	adjust_column_widths(list, table)
  end
  # ---------------- Populate Table ----------------
  def populate_table(rows, table, justify)
    headers = table.instance_variable_get(:@headers)
    cols = headers.size
    rows ||= []

    table.setTableSize(rows.size, cols)
    table.setColumnHeaderHeight(25)

    headers.each_with_index { |h, c| table.setColumnText(c, h.to_s) }
    rows.each_with_index do |row, r|
      row.each_with_index { |cell, c|
		table.setItemText(r, c, cell.to_s)
		if justify == "left" and c == 0
			table.setItemJustify(r,c, FXTableItem::LEFT)
		end
      }
      table.setRowText(r, (r+1).to_s)
    end

    table.visibleRows = [rows.size, 20].min
    table.visibleColumns = [cols, 8].min

    adjust_column_widths(rows, table)
  end

  # ------------------ Adjust column widths --------
  def adjust_column_widths(rows, table)
    headers = table.instance_variable_get(:@headers)
    return if headers.nil? || headers.empty?

    padding_px = 18
    max_width_px = 1200
    min_width_px = 40
    cols = headers.size

    (0...cols).each do |c|
      header_text = headers[c].to_s
      max_pixels = table.font.getTextWidth(header_text)
      rows.each do |row|
        cell_text = (c < row.size ? row[c].to_s : "")
        w = table.font.getTextWidth(cell_text)
        max_pixels = w if w > max_pixels
      end
      width_px = [[max_pixels + padding_px, min_width_px].max, max_width_px].min
      table.setColumnWidth(c, width_px)
    end
  end

 # -------------  C R E A T E ------------------------------
  def create
    super
    show(PLACEMENT_MAXIMIZED)
  end
end

if __FILE__ == $0
  app = FXApp.new
  MboxViewerTabs.new(app)
  app.create
  app.run
end
