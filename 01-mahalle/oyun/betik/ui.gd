class_name UI
## Ortak arayüz stili ve yardımcıları
const KEHRIBAR:=Color(.93,.64,.22)
const KIRIK:=Color(.95,.92,.86)
const SOLUK:=Color(.95,.92,.86,.62)
const ZEMIN:=Color(.055,.055,.065,.94)
const KIRMIZI:=Color(.85,.22,.17)
const YESIL:=Color(.42,.75,.38)
static var _tema:Theme
static func yazi(n:="600")->FontFile:
	return load({"600":"res://varliklar/yazi/barlow-condensed-600.ttf","700":"res://varliklar/yazi/barlow-condensed-700.ttf","500":"res://varliklar/yazi/barlow-500.ttf","anton":"res://varliklar/yazi/anton-400.ttf"}[n])
static func kutu(c:Color,r:=6,ic:=10,cizgi:=0,cr:=Color(1,1,1,.12))->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(ic)
	s.set_border_width_all(cizgi)
	s.border_color=cr
	return s
static func tema()->Theme:
	if _tema: return _tema
	var t:=Theme.new()
	t.default_font=yazi("600")
	t.default_font_size=24
	t.set_color("font_color","Label",KIRIK)
	for q in [["normal",Color(1,1,1,.07)],["hover",Color(1,1,1,.12)],["pressed",Color(.93,.64,.22,.95)],["disabled",Color(1,1,1,.03)]]:
		var b:=kutu(q[1],5,12)
		b.content_margin_left=20
		b.content_margin_right=20
		t.set_stylebox(q[0],"Button",b)
	t.set_stylebox("focus","Button",StyleBoxEmpty.new())
	t.set_stylebox("hover_pressed","Button",t.get_stylebox("pressed","Button"))
	t.set_color("font_color","Button",KIRIK)
	t.set_color("font_hover_color","Button",KIRIK)
	t.set_color("font_pressed_color","Button",Color(.08,.06,.03))
	t.set_color("font_hover_pressed_color","Button",Color(.08,.06,.03))
	t.set_color("font_disabled_color","Button",Color(1,1,1,.3))
	t.set_stylebox("panel","PanelContainer",kutu(ZEMIN,8,18))
	t.set_stylebox("panel","ScrollContainer",StyleBoxEmpty.new())
	var sl:=kutu(Color(1,1,1,.16),4,0)
	sl.content_margin_top=5
	sl.content_margin_bottom=5
	t.set_stylebox("slider","HSlider",sl)
	var sd:=kutu(KEHRIBAR,4,0)
	sd.content_margin_top=5
	sd.content_margin_bottom=5
	t.set_stylebox("grabber_area","HSlider",sd)
	t.set_stylebox("grabber_area_highlight","HSlider",sd)
	var im:=Image.create(36,36,false,Image.FORMAT_RGBA8)
	for y in 36:
		for x in 36: im.set_pixel(x,y,Color(.97,.94,.88,clampf(17-Vector2(x-17.5,y-17.5).length(),0,1)))
	var g:=ImageTexture.create_from_image(im)
	for n in ["grabber","grabber_highlight","grabber_disabled"]: t.set_icon(n,"HSlider",g)
	t.set_stylebox("background","ProgressBar",kutu(Color(1,1,1,.14),3,0))
	t.set_stylebox("fill","ProgressBar",kutu(KEHRIBAR,3,0))
	_tema=t
	return t
static func etiket(m:String,boy:=24,renk:=KIRIK,f:="600")->Label:
	var l:=Label.new()
	l.text=m
	l.add_theme_font_size_override("font_size",boy)
	l.add_theme_color_override("font_color",renk)
	l.add_theme_font_override("font",yazi(f))
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l
static func golgeli(l:Label,k:=4)->Label:
	l.add_theme_color_override("font_outline_color",Color(0,0,0,.65))
	l.add_theme_constant_override("outline_size",k)
	return l
static func dugme(m:String,f:Callable,boy:=24,ikon:="",min_g:=0.0)->Button:
	var b:=Button.new()
	b.text=m
	b.custom_minimum_size=Vector2(min_g,50)
	b.add_theme_font_size_override("font_size",boy)
	b.focus_mode=Control.FOCUS_NONE
	if ikon!="":
		b.icon=Ikon.al(ikon)
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",int(boy*1.15))
		b.add_theme_constant_override("h_separation",12)
	b.pressed.connect(func():
		Ses.arayuz()
		if f.is_valid(): f.call())
	return b
static func vk(a:=10)->VBoxContainer:
	var v:=VBoxContainer.new()
	v.add_theme_constant_override("separation",a)
	return v
static func hk(a:=10)->HBoxContainer:
	var v:=HBoxContainer.new()
	v.add_theme_constant_override("separation",a)
	return v
static func kaydir(ic:Control)->ScrollContainer:
	var s:=ScrollContainer.new()
	s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical=Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	s.scroll_deadzone=12
	ic.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	s.add_child(ic)
	return s
static func bosluk(x:=0.0,y:=0.0)->Control:
	var c:=Control.new()
	c.custom_minimum_size=Vector2(x,y)
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if x==0 and y==0:
		c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		c.size_flags_vertical=Control.SIZE_EXPAND_FILL
	return c
static func paragraf(m:String,boy:=22,renk:=SOLUK)->Label:
	var l:=etiket(m,boy,renk,"500")
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return l
static func bosalt(c:Node)->void:
	for k in c.get_children():
		c.remove_child(k)
		k.queue_free()
static func tam(c:Control)->Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c
## Çentik / Dynamic Island payları: x=sol y=üst z=sağ w=alt (arayüz birimi)
static func guvenli(v:Viewport)->Vector4:
	if not OS.has_feature("mobile"): return Vector4(24,14,24,14)
	var e:=Vector2(DisplayServer.window_get_size())
	var g:=DisplayServer.get_display_safe_area()
	var o:=v.get_visible_rect().size/e
	return Vector4(maxf(18,g.position.x*o.x),maxf(12,g.position.y*o.y),maxf(18,(e.x-g.end.x)*o.x),maxf(16,(e.y-g.end.y)*o.y))
