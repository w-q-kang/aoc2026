#!/usr/bin/env ruby
# encoding: UTF-8

require 'fox16'
include Fox

class MboxViewerTabs < FXMainWindow
  def initialize(app)
    @version = "0.0.1"
	super(app, "AoC 2026 - Day 1-6" + @version, opts: DECOR_ALL, x: 0, y: 60, width: 1880, height: 980)
    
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
    horiz3 = FXHorizontalFrame.new(box, LAYOUT_FILL_X)
     
    # --- Read AoC Day1 -----------------
    oca = FXButton.new(horiz, "AoC1")
    oca.connect(SEL_COMMAND) { do_aoc_1(0) }
    oca.font = mynfont
	
	# --- Read AoC Day2 -----------------
    ocb = FXButton.new(horiz, "AoC2")
    ocb.connect(SEL_COMMAND) { do_aoc_2a(0) }
    ocb.font = mynfont
	
	# --- Read AoC Day 3 -----------------
    occ = FXButton.new(horiz, "AoC3a")
    occ.connect(SEL_COMMAND) { do_aoc_3a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz, "AoC3b")
    ocd.connect(SEL_COMMAND) { do_aoc_3b(0) }
    ocd.font = mynfont
	
	# --- Read AoC Day 4 -----------------
    occ = FXButton.new(horiz2, "AoC4a")
    occ.connect(SEL_COMMAND) { do_aoc_4a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz2, "AoC4b")
    ocd.connect(SEL_COMMAND) { do_aoc_4b(0) }
    ocd.font = mynfont
	
	# --- Read AoC Day 5 -----------------
    occ = FXButton.new(horiz2, "AoC5a")
    occ.connect(SEL_COMMAND) { do_aoc_5a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz2, "AoC5b")
    ocd.connect(SEL_COMMAND) { do_aoc_5b(0) }
    ocd.font = mynfont
	
	# --- Read AoC Day 6 -----------------
    occ = FXButton.new(horiz2, "AoC6a")
    occ.connect(SEL_COMMAND) { do_aoc_6a(0) }
    occ.font = mynfont
	
	ocd = FXButton.new(horiz2, "AoC6b")
    ocd.connect(SEL_COMMAND) { do_aoc_6b(0) }
    ocd.font = mynfont
	
    # --- General -------------------
    @message = FXLabel.new(horiz3, "--Message--")
    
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

	# =========D A Y 1 =========== 
  def do_aoc_1(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			if extlist.has_key?(item)
				v = line.to_i
				extlist[item] = extlist[item] + 1
			else
				extlist[item] = 1
			end
		end	
	
		sortlist = extlist.sort_by { |key, value| value }.to_h
	
		sortlist.each do |key, value|
			subjectlist.push([key, value])
		end
	end
	
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["number", "count"])
	
	populate_strings(subjectlist, table, "right", 2)
    outfile = File.join(directory, "result_aoc1.csv")
    File.open(outfile, "w") do |file|
		sortlist.each do |key, value|
			file.puts(key + ";" + value.to_s)
		end
	end
end
	# =========D A Y 2 =========== 
  def do_aoc_2a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	moves = {"rr" => 6, "oo" =>  6, "yy" =>  6, "gg" =>  6, "bb" => 6, "vv" => 6,
	"ro" => 1, "oy" => 1, "yg" => 1, "gb" => 1, "bv" => 1, "vr" => 1, 
	"ry" => 2, "og" => 2, "yb" => 2, "gv" => 2, "br" => 2, "vo" => 2,
	"rg" => 3, "ob" => 3, "yv" => 3, "gr" => 3, "bo" => 3, "vy" => 3,
	"rb" => 4, "ov" => 4, "yr" => 4, "go" => 4, "by" => 4, "vg" => 4,
	"rv" => 5, "or" => 5, "yo" => 5, "gy" => 5, "bg" => 5, "vb" => 5
	}

	directory = "?"
	item = "" 
	subjectlist = []
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = item + line.chomp
		end	
		puts item.length
		c0 = "r"
		count = 0
		item.split("").each do |i|
			move = c0 + String(i)
			count = count + moves[move]
			subjectlist.push([move, count])
			c0 = String(i)
		end
	end
	
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["move", "distance"])
	
	populate_strings(subjectlist, table, "right", 2)
    outfile = File.join(directory, "result_aoc2.csv")
    File.open(outfile, "w") do |file|
		subjectlist.each do |key|
			file.puts(key)
		end
	end
end
	
	# =========D A Y 3 =========== 
  def do_aoc_3a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	@row = 0
	@col = 0
	
	@array = []
	
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			@col = 0
			@array[@row] ||= []
			item.split("").each do |i|
				entry = String(i)
				if entry == "#"
					@array[@row][@col] = 1
					subjectlist.push([@row,@col])
					@count += 1
				else
					@array[@row][@col] = 0
				end
				@col += 1
			end
			@row += 1
		end	
	
	end
	@message.text = "found " + @count.to_s + " trees"
	sum = count_squares(@row)
	@message.text = @message.text + " - there are " + sum.to_s + " squares."
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["row", "col"])

	populate_strings(subjectlist, table, "right", 2)
  end

  def do_aoc_3b(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	@row = 0
	@col = 0
	
	@array = []
	
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			@col = 0
			@array[@row] ||= []
			item.split("").each do |i|
				entry = String(i)
				if entry == "#"
					@array[@row][@col] = 1
					subjectlist.push([@row,@col])
					@count += 1
				else
					@array[@row][@col] = 0
				end
				@col += 1
			end
			@row += 1
		end	
	
	end
	@message.text = "found " + @count.to_s + " trees"
	sum = count_squares(@row)
	sum +=count_rot_squares(@row)
	@message.text = @message.text + " - there are " + sum.to_s + " squares."
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["row", "col"])

	populate_strings(subjectlist, table, "right", 2)
  end

  def count_squares(n)
	count = 0
	for i in 0..n-2
		for j in 0..n-2
			if @array[i][j] == 1
				m = n - [i,j].max
				for x in 1..m
					if (i+x) <=n-1 and (j+x) <= n-1
						if @array[i+x][j]==1 and @array[i][j+x]==1 and @array[i+x][j+x]==1
							count += 1
						end
					end
				end
			end
		end
	end
	count
	
  end
  
  def count_rot_squares(n)
	count = 0
	m = n-1
	for i in 0..n-2
		for j in 0..n-2
			if @array[i][j] == 1
				for x in 1..m
					for y in 1..m
						if i+x+y <= m and j+y <= m and j-x >=0 and j+y-x >=0 and j+x-x <= m
							if @array[i+x][j+y]==1 and @array[i+y][j-x]==1 and @array[i+x+y][j+y-x]==1
								count += 1
							end
						end
					end
				end
			end
		end
	end
	count
  end
  
  # =========D A Y 4a =========== 
    def do_aoc_4a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	
	total = 0
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			@count += 1
			item = line.chomp
			seq = find_sequence(item)
			total += seq.length()
			subjectlist.push([item, seq, total])
		end	
	
	end
	@message.text = "found " + @count.to_s + " labels"
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["item", "seq", "length"])

	populate_strings(subjectlist, table, "right", 3)
  end

    # =========D A Y 4b =========== 
    def do_aoc_4b(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	
	total = 0
	barcode = ""
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			@count += 1
			item = line.chomp
			barcode += item
		end	
		seq = find_sequence(barcode)
		total = seq.length()
		subjectlist.push([barcode, seq, total])
	end
	@message.text = "found " + @count.to_s + " labels"
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["item", "seq", "length"])

	populate_strings(subjectlist, table, "right", 3)
  end


  def find_sequence(item)
	array = []
	l = item.length()
	
	for s in 1..l
		# setup initial array
		array = []
		for p in 0..s-1
			array[p] = "?"
		end
		idx = -1
		found = true
		item.split("").each do |i|
			idx += 1
			entry = String(i)
			pos = idx % s
			if entry != "?"
				if array[pos] == "?"
					array[pos] = entry
				elsif array[pos] != entry
					# not found
					found = false
					break
				end
			end
		end
		if found
			break
		end
	end
	if !found
		puts "no sequence found for " + item
		result = "--not found"
	else
		result = array.join("")
	end
	result
  end
  
    # =========D A Y 5a =========== 
    def do_aoc_5a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	
	total = 0
	item = ""
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			puts item
		end	
	end
	
	buttons = get_buttons(item)
	subjectlist = []
	@values = {}
	@values[0] = 1
	brute_force(buttons)
	total = 0
	@values.each_key do |key|
		total += key
		subjectlist.push([key, total])
	end
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["values","sum"])
	@message.text = "number of sequences checked:" + String(@count)
	populate_strings(subjectlist, table, "right", 2)
  end
  
    # =========D A Y 5b =========== 
    def do_aoc_5b(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	@count = 0
	
	total = 0
	item = ""
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			item = line.chomp
			puts item
		end	
	end
	
	buttons = get_buttons(item)
	subjectlist = []
	@values = {}
	@values[0] = 1
	
	old = 0
	curr = 1
	rounds = 0
	until old == curr do  
		rounds += 1
		one_round(buttons)
		old = curr
		curr = @values.length()
	end
	
	total = 0
	@values.each_key do |key|
		total += key
		subjectlist.push([key, total])
	end
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["values","sum"])
	@message.text = "number of rounds:" + String(rounds)
	populate_strings(subjectlist, table, "right", 2)
  end
  
  def get_buttons(item)
	buttons = []
	text = item.delete("[")
	text = text.delete(" ")
	puts text
	text.split("]").each do |i|
		entry = String(i)
		buttons.push(entry)
	end
	buttons
  end
  
  def brute_force(buttons)
	len = buttons.length()
	vali = 0
	valj = 0
	valk = 0
	@count = 0
	for i in 0..len
		vali = apply(0, i, buttons)
		for j in 0..len
			valj = apply(vali, j, buttons)
			for k in 0..len
				valk = apply(valj, k, buttons)
				@values[valk] = 1
				@count += 1
				
			end
		end
	end
  end 

  # could be tuned, but not necessary
  def one_round(buttons)
	len = buttons.length()
	list = @values.keys
	list.each do |l| 
		for i in 0..len-1
			val = apply(l, i, buttons)
			if val < 10000
				@values[val] = 1
			end
		end
	end
  end
			
  def apply(val, index, buttons)
	result = 0
	list = ["0","1","2","3","4","5","6","7","8","9"]
	if index >= buttons.length()
		# do nothing
	else
		b = buttons[index]
		if b[0] == "*"
			result = val * b[1].to_i
		elsif b[0] == "/"
			# assuming integer division
			result = val / b[1].to_i
		elsif b== "bksp"
			str = val.to_s
			str = str.chop
			if str.length() == 0
				result = 0
			else
				result = str.to_i
			end
		elsif b == "oct"
			str = val.to_s(8)
			result = str.to_i
		elsif b.include?("->")
			str = val.to_s
			str = str.gsub(b[0], b[3])
			result = str.to_i
		elsif list.include?(b)
			# append
			if val == 0
				result = b.to_i
			else
				str = val.to_s + b
				result = str.to_i
			end
		else
			@message.text = "unknown operation " + b
		end
		#puts String(val) + " " + b + "= " + String(result)
	end
	result
  end
	
  # =========D A Y 6a =========== 
  def do_aoc_6a(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	count = 0
	connections = {}
	
	total = 0
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			count += 1
			item = line.chomp
			set_connections(item, connections)
		end	
	end
	
	@message.text = "found " + count.to_s + " lines"
	
	sorted = connections.sort_by(&:first).to_h
	sorted.each do |key, value|
		subjectlist.push([key, value.join(","), value.length()])
	end

	found = true
	puts connections.length().to_s + " connectors"
	
	outfile = File.join(directory, "rings_aoc6.csv")
    file = File.open(outfile, "w")
	round = 1
	until connections.length() == 1 do
		list = get_edge_connectors(connections)
		file.puts(round.to_s + ";" + list.join(";"))
		list.each do |l|
			others = connections[l]
			connections.delete(l)
			others.each do |r|
				old = connections[r]
				old.delete(l)
				if old.length() == 4
					puts "this did not work"
					@message.text = "algorithm failed"
					found = false
				end
				connections[r] = old
			end
		end
		round += 1
		puts connections.length().to_s + " connectors"
	end
	file.close
	if found
		@message.text = connections.keys.join(",")
	end
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["item", "connections", "length"])

	populate_strings(subjectlist, table, "right", 3)
  end
	
  # =========D A Y 6b =========== 
  def do_aoc_6b(tab_index)
	@dialog = FXFileDialog.new(self, 'Open file')
	@dialog.selectMode = SELECTFILE_EXISTING
    @dialog.patternList = ['Text files (*.txt)', '*.txt', 'All files (*)', '*']
	extlist = {}
	subjectlist = []
	directory = "?"
	count = 0
	# we need two copies here, since one is destroyed and clone doesn't do a deep copy
	connections = {}
	conns = {}
	
	total = 0
	if @dialog.execute != 0
		puts "Selected: #{@dialog.filename}"
		directory = File.dirname(@dialog.filename)
		File.foreach(@dialog.filename) do |line|
			count += 1
			item = line.chomp
			set_connections(item, connections)
			set_connections(item, conns)
		end	
	end
	
	@message.text = "found " + count.to_s + " lines"
	
	found = true
	
	distance = 20
	rings = {}
	until connections.length() == 1 do
		list = get_edge_connectors(connections)
		list = list.sort
		rings[distance] = list
		puts "dist " + distance.to_s
		list.each do |l|
			others = connections[l]
			connections.delete(l)
			others.each do |r|
				old = connections[r]
				old.delete(l)
				if old.length() == 4
					@message.text = "algorithm failed"
					found = false
				end
				connections[r] = old
			end
		end
		distance -= 1
		puts connections.length().to_s + " connectors"
	end

	if found
		@message.text = connections.keys.join(",")
	end
	

	
	# build up the bars
	
	# we know that 215 is at the center
	inner = rings[1]
	center = conns["215"]

	rays = []
	inner.each do |i|
		if center.include?(String(i))
			puts "found axis " + String(i)
			rays.push(String(i))
		end
	end
	ray0 = ["215", rays[0]]
	ray1 = ["215", rays[1]]
	ray2 = ["215", rays[2]]
	ray3 = ["215", rays[3]]
	
	for r in 2..20
		inner = rings[r]
		r0 = ray0[-1]
		c0 = conns[r0]
		r1 = ray1[-1]
		c1 = conns[r1]
		r2 = ray2[-1]
		c2 = conns[r2]
		r3 = ray3[-1]
		c3 = conns[r3]
		inner.each do |i|
			if c0.include?(String(i))
				ray0.push(String(i))
			elsif c1.include?(String(i))
				ray1.push(String(i))
			elsif c2.include?(String(i))
				ray2.push(String(i))
			elsif c3.include?(String(i))
				ray3.push(String(i))
			end
		end
	end
	
	outfile = File.join(directory, "semiaxes_aoc6.csv")
    file = File.open(outfile, "w")
	file.puts(ray0.join(";"))
	file.puts(ray1.join(";"))
	file.puts(ray2.join(";"))
	file.puts(ray3.join(";"))
	file.close
	
	# sort the rings by their connections
	# thus the sequence is clockwise or counterclockwies we dont know which one				
	for r in 1..20
		ring = rings[r]
		last = "0"
		start = String(ring[0])
		curr = start
		newring = [curr]
		while true do
			conn = conns[curr]
			found = "?"
			conn.each do |i|
				if String(i) != last and ring.include?(String(i))
					found = String(i)
					break
				end
			end
			newring.push(found)
			last = curr
			curr = found
			if found == start
				break
			end
		end
		rings[r] = newring
	end
	
	outfile = File.join(directory, "sorted_rings_aoc6.csv")
    file = File.open(outfile, "w")
	rings.each do |key, value|
		file.puts(key.to_s + ";" + value.join(";"))
		subjectlist.push([key, value, value.length()])
	end
	file.close
	table = @tables[tab_index]
	table.instance_variable_set(:@headers, ["ring", "members", "length"])

	populate_strings(subjectlist, table, "right", 3)
  end	
	
  def set_connections(item, connections)
	parts = item.split("-")
	left = String(parts[0])
	right= String(parts[1])
	right.split(",").each do |i|
		r = String(i)
		if connections.key?(left)
			old = connections[left]
			old.push(r)
			connections[left] = old
		else
			connections[left] = [r]
		end
		
		if connections.key?(r)
			old = connections[r]
			old.push(left)
			connections[r] = old
		else
			connections[r] = [left]
		end
	end
  end
  
  def get_edge_connectors(connections)
	list = []
	connections.each do |key, value|
		if value.length() < 4
			list.push(key)
		end
	end
	list
 end
		
  # ---------------- Populate Table ----------------
  # TODO: this function only accepts up to three columns, should be revised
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
