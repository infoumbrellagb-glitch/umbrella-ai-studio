class_name Ikon
## Arayüz simgeleri: SVG yolları çalışma anında çizilir (24x24, çizgi)
static var _b:={}
const Y:={
"ates":"<circle cx='12' cy='12' r='2.2' fill='W' stroke='none'/><path d='M12 3v5M12 16v5M3 12h5M16 12h5'/>",
"nisan":"<circle cx='12' cy='12' r='8'/><path d='M12 2v6M12 16v6M2 12h6M16 12h6'/>",
"zipla":"<path d='M6 13l6-6 6 6M6 19l6-6 6 6'/>",
"comel":"<circle cx='14' cy='5' r='2'/><path d='M13 8l-4 5 5 2-2 6M9 13l-4 1M14 9l4 3'/>",
"yat":"<circle cx='19' cy='13' r='2'/><path d='M17 15l-6 2H3M12 17l-1-4 4-1'/>",
"doldur":"<path d='M20 11a8 8 0 1 0-1.5 5.5M20 5v6h-6'/>",
"yumruk":"<path d='M6 11V8a1.8 1.8 0 0 1 3.6 0V7a1.8 1.8 0 0 1 3.6 0v1a1.8 1.8 0 0 1 3.6 0v1a1.6 1.6 0 0 1 3 1v4a6 6 0 0 1-6 6h-2a6 6 0 0 1-6-6v-2z'/>",
"omuz":"<path d='M4 8h13l-3-3M20 16H7l3 3'/>",
"siper":"<path d='M4 5h7v14H4zM4 10h7M4 14.500h7'/><circle cx='17' cy='8' r='2'/><path d='M17 10v5l-2 5M17 15l3 5'/>",
"bak":"<path d='M2 12s4-6.500 10-6.500S22 12 22 12s-4 6.500-10 6.500S2 12 2 12z'/><circle cx='12' cy='12' r='2.800'/>",
"kos":"<circle cx='15' cy='4.500' r='2'/><path d='M8 9l4-2 3 4 4 1M12 8l-2 6 4 3v5M10 14l-2 4-4 1'/>",
"mik":"<rect x='9' y='3' width='6' height='11' rx='3'/><path d='M5 11a7 7 0 0 0 14 0M12 18v3'/>",
"saglik":"<path d='M12 5v14M5 12h14' stroke-width='4'/>",
"canta":"<path d='M5 9h14v11H5zM8 9V7a4 4 0 0 1 8 0v2M9 14h6'/>",
"telefon":"<rect x='7' y='2.500' width='10' height='19' rx='2'/><path d='M11 18.500h2'/>",
"harita":"<path d='M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2zM9 4v14M15 6v14'/>",
"dur":"<path d='M8 5v14M16 5v14' stroke-width='3'/>",
"konus":"<path d='M4 5h16v11H11l-5 4v-4H4zM8 9h8M8 12h5'/>",
"kapi":"<path d='M6 21V4l9-1v18M15 5h3v16M3 21h18M12 12v1'/>",
"araba":"<path d='M3 16v-4l3-1 2-4h8l2 4 3 1v4zM7 11h10'/><circle cx='7.500' cy='16.500' r='2'/><circle cx='16.500' cy='16.500' r='2'/>",
"in":"<path d='M10 4H4v16h6M9 12h11l-4-4M20 12l-4 4'/>",
"gaz":"<path d='M12 20V5M6 11l6-6 6 6'/>","fren":"<path d='M12 4v15M6 13l6 6 6-6'/>",
"sol":"<path d='M20 12H5M11 6l-6 6 6 6'/>","sag":"<path d='M4 12h15M13 6l6 6-6 6'/>",
"elfreni":"<circle cx='12' cy='12' r='7'/><path d='M12 8v5M12 16v.01M3 6a10 10 0 0 0 0 12M21 6a10 10 0 0 1 0 12'/>",
"korna":"<path d='M4 10v4h3l6 4V6L7 10zM16 9a4 4 0 0 1 0 6M18.500 6.500a8 8 0 0 1 0 11'/>",
"far":"<path d='M10 6a6 6 0 0 0 0 12c3 0 4-3 4-6s-1-6-4-6zM17 8l4-1M17 12h4M17 16l4 1'/>",
"kamera":"<path d='M3 8h4l2-3h6l2 3h4v11H3z'/><circle cx='12' cy='13' r='3.500'/>",
"siren":"<path d='M6 17v-4a6 6 0 0 1 12 0v4M4 20h16M12 3v1M4 6l1 1M20 6l-1 1'/>",
"otur":"<path d='M7 4v9h9v7M7 13v7M7 9h6'/>","ara":"<circle cx='10' cy='10' r='6'/><path d='M15 15l6 6'/>","al":"<path d='M5 12V6M9 12V4M13 12V5M17 12V7M5 12c0 5 3 8 6 8s6-3 6-8'/>",
"kaldir":"<path d='M12 21s-8-5-8-11a4 4 0 0 1 8-2 4 4 0 0 1 8 2c0 6-8 11-8 11z'/>",
"kisi":"<circle cx='12' cy='8' r='4'/><path d='M4 21a8 8 0 0 1 16 0'/>","kisiler":"<circle cx='9' cy='8' r='3.500'/><path d='M2.500 20a6.500 6.500 0 0 1 13 0M16 5a3.500 3.500 0 0 1 0 6.500M17.500 14a6 6 0 0 1 4 6'/>",
"mesaj":"<path d='M3 5h18v13H3zM3 6l9 7 9-7'/>","banka":"<path d='M3 10l9-6 9 6M5 10v8M10 10v8M14 10v8M19 10v8M3 20h18'/>","gorev":"<path d='M6 3h12v18H6zM9 8h6M9 12h6M9 16h4'/>","ayar":"<circle cx='12' cy='12' r='3.200'/><path d='M12 2.500v3M12 18.500v3M2.500 12h3M18.500 12h3M5.300 5.300l2.100 2.100M16.600 16.600l2.100 2.100M18.700 5.300l-2.100 2.100M7.400 16.600l-2.100 2.100'/>",
"galeri":"<path d='M3 5h18v14H3zM3 16l5-5 4 4 3-3 6 5'/><circle cx='16' cy='9' r='1.500'/>","arama":"<path d='M6 3l3 1 1 4-2 2a12 12 0 0 0 6 6l2-2 4 1 1 3c0 2-2 3-4 3C9 21 3 15 3 7c0-2 1-4 3-4z'/>","kapat":"<path d='M5 5l14 14M19 5L5 19'/>","geri":"<path d='M15 5l-7 7 7 7'/>","hoparlor":"<path d='M4 10v4h3l5 4V6L7 10zM15 9a4 4 0 0 1 0 6'/>","yildiz":"<path d='M12 3l2.700 6 6.300.600-4.800 4.300 1.400 6.300L12 17l-5.600 3.200 1.400-6.300L3 9.600 9.300 9z' fill='W'/>","kilit":"<path d='M6 11h12v9H6zM8.500 11V8a3.500 3.500 0 0 1 7 0v3'/>","ev":"<path d='M3 11l9-7 9 7M6 9v11h12V9M10 20v-6h4v6'/>","uyku":"<path d='M20 14a8 8 0 1 1-9-10 7 7 0 0 0 9 10z'/>"}
static func al(ad:String)->Texture2D:
	if _b.has(ad): return _b[ad]
	var s="<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='W' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>"+Y.get(ad,Y.kapat)+"</svg>"
	var i:=Image.new()
	i.load_svg_from_string(s.replace("W","#ffffff"),4.0)
	i.generate_mipmaps()
	_b[ad]=ImageTexture.create_from_image(i)
	return _b[ad]
