#!/usr/bin/env ruby
# encoding: UTF-8

require 'set'

  def do_aoc_11b(filename1, filename2)
	puts filename1
	puts filename2
	outfile = "aoc11b_steps.txt"
	file = File.open(outfile, "w")
	file.puts("after step - bagcount")
	file.close
	item = "" 
	
	# read instructions
	@instructions = []
	directory = File.dirname(filename1)
	File.foreach(filename1) do |line|
		item = line.chomp
		entry = get_inverted_instruction(item)
		@instructions.push (entry)
	end	
	@instructions = @instructions.reverse
	puts @instructions.length().to_s + " instructions read"
	
	# read bag (start with 2026,2026)
	bag = []	
	File.foreach(filename2) do |line|
		item = line.chomp
		parts = item.split(",")
		bag.push ([parts[0].to_i, parts[1].to_i])
	end	
	puts "bag.length= " + bag.length().to_s
    i = 0	

	@instructions.each do |instr|
		i += 1
		puts "starting instruction " +  i.to_s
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
	file = File.open(outfile, "a")
	file.puts( "sum of results= " + total.to_s)
	file.close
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

if ARGV.length < 2
	puts "needs 2 files: instructions and initial bag"
else
	do_aoc_11b(ARGV[0], ARGV[1])
end
