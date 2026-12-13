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
     tab_titles = ["AoC2026 - Day 11"]

    box = FXGroupBox.new(vframe, "", GROUPBOX_NORMAL | LAYOUT_FILL_X | FRAME_RIDGE)
    horiz = FXHorizontalFrame.new(box, LAYOUT_FILL_X)
    horiz2 = FXHorizontalFrame.new(box, LAYOUT_FILL_X)
     
 	# --- Read AoC Day 11 -----------------
    occ = FXButton.new(horiz, "AoC11a")
    occ.connect(SEL_COMMAND) { do_aoc_11a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz, "AoC11b")
    ocd.connect(SEL_COMMAND) { do_aoc_11b(0) }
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
  # =========D A Y 11a=========== 
  def do_aoc_11a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	@instructions = []
	
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = get_instruction(item)
			@instructions.push (entry)
		end	
	end
			
    acc = 2026	
	@instructions.each do |instr|
		acc = do_instruction(acc, instr)
	end

	@message.text = "result acc" + acc.to_s
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, [])
  end

  def get_instruction(item)
	parts = item.split("=")
	instr = parts[1]
	parts = instr.split(" ")
	puts item
	parts
  end
  
  def do_instruction(acc1, instr)
	cond = true
	acc = acc1
	left = instr[0]
	op = instr[1]
	right = instr[2]
	if instr.length() > 3
		cond = false
		cleft = instr[4]
		cop = instr[5]
		cright = instr[6]
		l = get_value(cleft, acc)
		r = get_value(cright, acc)
		if cop == "<"
			cond = l < r
		elsif cop == ">"
			cond = l > r
		else
			puts "unknown relational operator " + cop
		end
	end
	if cond
		if left == "acc"
			if op == "+"
				acc += get_value(right, acc)
			elsif op == "-"
				acc -= get_value(right, acc)
			else
				puts "unknown operator " + op
			end
		elsif right == "acc"
			if op == "+"
				acc += get_value(left, acc)
			elsif op == "-"
				acc = get_value(left, acc) - acc
			else
				puts "unknown operator " + op
			end
		end
	end
	
	acc
  end
  
  def get_value(item, acc)
	result = acc
	if item != "acc"
		result = item.to_i
	end
    result
  end
  
   # =========D A Y 11b =========== 
  # this version uses pairs instead of ranges
  # its slow, you should use the console version (aoc11b.rb) + YJIT
  def do_aoc_11b(tab_index)
 	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	@instructions = []
	subjectlist = []

	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = get_inverted_instruction(item)
			@instructions.push (entry)
		end	
	end
	
	puts "starting"
	@instructions = @instructions.reverse
			
    bag = [[2026,2026]]
    i = 0	
    outfile = File.join(directory, "aoc11b_steps.txt")
	file = File.open(outfile, "w")
	file.puts("after step - bagcount")
	file.close
	@instructions.each do |instr|
		i += 1
		puts i.to_s + " - " + bag.length().to_s
		newbag = []
		isnew = true
		bag.each do |accs|
			result = do_reversed_instruction(accs, instr)
			rlen = result.length()
			if isnew
				newbag.concat(result)
				isnew = false
			elsif rlen > 0
				r0 = result[0]
				r1 = []
				if rlen == 2
					r1 = result[1]
				end
				add1 = true
				add2 = rlen == 2
				nextbag = []
				newbag.each do |r|
					if r.max + 1 == r0[0]
						nextbag.push([r[0],r0[1]])
						add1 = false
					elsif r0[1] + 1 == r[0]
						nextbag.push([r0[0],r[1]])
						add1 = false
					elsif rlen == 2 and r[1] + 1 == r1[0]
						nextbag.push([r[0],r1[1]])
						add2 = false
					elsif rlen == 2 and r1[1] + 1 == r[0]
						nextbag.push([r1[0],r[1]])
						add2 = false
					else
						nextbag.push(r)
					end
				end
				if add1
					nextbag.push(result[0])
				end
				if add2
					nextbag.push(result[1])
				end
				newbag = nextbag

			end
		end
		newbag = cleanup(newbag, outfile)
		bag = newbag
		file = File.open(outfile, "a")
		file.puts(i.to_s + " - " + bag.length().to_s)
		file.close
		bagfile = "aoc11bag_" + i.to_s + ".txt"
		file2 = File.open(bagfile, "w")
		bag.each do |b|
			file2.puts(b[0].to_s + "," + b[1].to_s)
		end
		file2.close
	end
	
	total = 0
	bag.each do |r|
		total += r.max - r.min + 1
	end
	@message.text = "sum of results= " + total.to_s

	table = @tables[tab_index]
  end
  
  def get_inverted_instruction(item)
	parts = item.split("=")
	instr = parts[1]
	parts = instr.split(" ")
	op = parts[1]
	
	newop = ""
	num1 = 0
	relop = ""
	relnum = 0
	if op == "+"
		newop = "-x"
		num1 = parts[2].to_i
	else
		newop = "-a"
		num1 = parts[0].to_i
	end
	
	hasCond = parts.length() > 3
		
	if hasCond 
		relop = parts[5]
		relnum = parts[6].to_i
	end
	# there are only 2 instructions:
	# acc = acc + x => acc = acc - x '-x'
	# acc = x - acc => acc = x - acc '-a'
	# we therefore only need to save the op and the number
	# also everxy cond is of the form 'if' acc <relop> number
	# we therefore only need the relop and the number
	
	code = [newop, num1]
	if hasCond
	  code = [newop, num1, relop, relnum]
	end
	code
  end

  def do_reversed_instruction(acc, instr)
	acc1 = acc[0]
	acc2 = acc[1]
	hasCond = instr.length() > 2
	result = []
	op = instr[0]
	num = instr[1]
	if op == "-x"
		acc1 -= num
		acc2 -= num
	elsif op == "-a"
		acc1 = num - acc1
		acc2 = num - acc2
		# must be swapped!!
		acc1,acc2 = acc2,acc1
	end
	
	if !hasCond
		return [[acc1,acc2]]
	else
		relop = instr[2]
		relnum = instr[3]
		if relop == "<"
			if acc2 < relnum
				result.push([acc1,acc2])
			elsif acc1 < relnum
				result.push([acc1,relnum-1])
			end
			if acc[0] >= relnum
				result.push(acc)
			elsif acc[1] >= relnum
				result.push([relnum,acc[1]])
			end
		else
			if acc1 > relnum
				result.push([acc1,acc2])
			elsif acc2 > relnum
				result.push([relnum+1,acc2])
			end
			if acc[1] <= relnum
				result.push(acc)
			elsif acc[0] <= relnum
				result.push([acc[0],relnum])
			end
		end
	end
	result
  end

  def cleanup(bag, outfile)
  	file = File.open(outfile, "a")
	file.puts("before cleanup: " + bag.length().to_s)
	file.close
	oldbag = bag.sort_by { |x, y| x }
	newbag = []
	goon = true
	total = 0
	before = oldbag.length()
	while goon
		total += 1
		max = oldbag.length() - 1
		skip = false
		goon = false
		newbag = []
		for i in 0..max
			if skip
				skip = false
			elsif i < max && oldbag[i][1] + 1 == oldbag[i+1][0]
				newbag.push([oldbag[i][0],oldbag[i+1][1]])
				skip = true
				goon = true
			elsif i < max && oldbag[i][1] >= oldbag[i+1][0]
				newbag.push([oldbag[i][0],[oldbag[i][1],oldbag[i+1][1]].max])
				skip = true
				goon = true
			else
				newbag.push(oldbag[i])
			end
		end
		oldbag = newbag
	end
	
	after = newbag.length()
	puts "cleanups: " + total.to_s + " reduction: " + (before - after).to_s
	newbag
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
		
		if len > 3
			col3 = l[3].to_s
			table.setItemText(r, 3, col3)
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
