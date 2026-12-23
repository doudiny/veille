extends RefCounted
## Atlas commun aux deux dés, composé une fois en mémoire avec la police du jeu.
const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")
const SIZE := Vector2i(128,0)
const CELL := Vector2i(192,128)
const ADVANCE := 6
static var _atlas: ImageTexture

static func build() -> ImageTexture:
	if _atlas: return _atlas
	var font := FontFile.new()
	font.data = FONT.data
	var digits: Array[Image] = []
	for code in "0123456789":
		var glyph := font.get_glyph_index(SIZE.x,code.unicode_at(0),0)
		font.render_glyph(0,SIZE,glyph)
		var index := font.get_glyph_texture_idx(0,SIZE,glyph)
		var frame := font.get_glyph_uv_rect(0,SIZE,glyph)
		var image := font.get_texture_image(0,SIZE,index).get_region(Rect2i(frame))
		image.convert(Image.FORMAT_RGBA8)
		digits.append(image)
	var sheet := Image.create(CELL.x*5,CELL.y*4,false,Image.FORMAT_RGBA8)
	for i in 20:
		var tag := str(i+1)
		var width := ADVANCE*(tag.length()-1)
		for code in tag:
			width += digits[code.to_int()].get_width()
		var origin := Vector2i(i%5,floori(i/5.0))*CELL
		var x := floori((CELL.x-width)*.5)
		for code in tag:
			var digit := digits[code.to_int()]
			var y := floori((CELL.y-digit.get_height())*.5)
			sheet.blit_rect(digit,Rect2i(Vector2i.ZERO,digit.get_size()),origin+Vector2i(x,y))
			x += digit.get_width()+ADVANCE
	sheet.generate_mipmaps()
	_atlas = ImageTexture.create_from_image(sheet)
	return _atlas
