#!/usr/bin/env ruby
# encoding: UTF-8

require 'fox16'
require "rbconfig"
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
    occ = FXButton.new(horiz, "AoC8a")
    occ.connect(SEL_COMMAND) { do_aoc_8a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz, "AoC8b")
    ocd.connect(SEL_COMMAND) { do_aoc_8b(0) }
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

  # =========D A Y 8 =========== 
  def do_aoc_8a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	subjectlist = []
	reshash = {}
	varhash = {}
	seed = ""
	pstart = 0
	plength = 0

	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = item.gsub(" ", "")
			parts = entry.split(":")
			if parts[0] == "Seed"
				seed = parts[1]
			elsif parts[0] == "Passwordstart"
				pstart = parts[1].to_i
			elsif parts[0] == "Passwordlength"
				plength = parts[1].to_i
			end
		end	
		
		pwd = generate_password(seed, pstart, plength)
		puts pwd
		@message.text = "password is " +pwd
	end
  end
	
	def generate_password(seed, pstart, plength)
		seq = seed
		run = 0
		while seq.length() < pstart+plength - 1
			run += 1
			# indexing starts at zero
			sub = seq[run-1, run]
			seq += sub.reverse
		end
		
		pwd = seq[pstart-1, plength]
		pwd
	end
	
  def do_aoc_8b(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	directory = "?"
	item = "" 
	subjectlist = []
	reshash = {}
	varhash = {}
	seed = ""
	pstart = 0
	plength = 0
	subjectlist = []
	
	puts "size"
	puts RbConfig::CONFIG["SIZEOF_LONG"]
	puts "size"
	
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			entry = item.gsub(" ", "")
			parts = entry.split(":")
			if parts[0] == "Seed"
				seed = parts[1]
			elsif parts[0] == "Passwordstart"
				pstart = parts[1].to_i
			elsif parts[0] == "Passwordlength"
				plength = parts[1].to_i
			end
		end	
		
		
		pwd = getrun(seed, pstart, plength)
		puts pwd
		n = pwd[0]
		l = pwd[1]
		
		# now expand the string to length >= 2*n-1
		seq = seed
		run = 0
		while seq.length() < 2*n-1
			run += 1
			# indexing starts at zero
			sub = seq[run-1, run]
			seq += sub.reverse
		end
		
		# now get the part that has to be appended
		sub = seq[n-1,n]
		sub = sub.reverse
		
		# it starts a pos. l+1 (1-based)
		
		# pwd start is at pos (1-based)
		ps = 100000000000000 + pstart
		puts String(ps)
		#we have to subtract the length before the current run
		puts String(l)
		psx = ps - l
		puts "psx=" + String(psx)
		
		# result should start at psx (1-based)
		psx = psx - 1
		puts 
		puts "psx =" + String(psx)
		password = sub[psx, plength]
		
						
		@message.text = "current run is " + n.to_s + " length before run is " + l.to_s
		subjectlist.push(["current run is", n])
		subjectlist.push(["length before run is", l])
		subjectlist.push(["seq length is", seq.length()])
		subjectlist.push(["... after x runs, x=", run])
		subjectlist.push(["password is", password])
		table = @tables[tab_index]
		table.instance_variable_set(:@headers, ["entry", "value"])
	
	populate_strings(subjectlist, table, "right", 2)
	end
  end	
  def getrun(seed, pstart, plength)
	n = 14000000
	l = (n*n + n ) / 2 + seed.length()
	m = 100000000000000 + pstart
	puts m
	i = seed.length()
	while l < m
		n += 1
		l = (n*n + n ) / 2 + i
	end
	t = n - 1
	l = (t *t + t) / 2 + i
	[n,l] 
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
