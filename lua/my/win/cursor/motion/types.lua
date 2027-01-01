--- @class my.win.cursor.motion.paragraph_start.Opts

--- @class my.win.cursor.motion.paragraph_end.Opts

--- @class my.win.cursor.motion.line.Opts
--- @field mcursor? boolean default true
--- @field cursor? boolean default true

--- @class my.win.cursor.motion.non_blank_line_start.Opts: my.win.cursor.motion.line.Opts
--- @field smart? boolean default true

--- @class my.win.cursor.motion.non_blank_line_end.Opts: my.win.cursor.motion.line.Opts
--- @field smart? boolean default true

--- @class my.win.cursor.motion.line_start.Opts: my.win.cursor.motion.line.Opts
--- @field smart? boolean default true

--- @class my.win.cursor.motion.line_end.Opts: my.win.cursor.motion.line.Opts
--- @field smart? boolean default true

--- @class my.win.cursor.motion.create_line_motion.Config.Col.Context
--- @field win integer
--- @field buf integer
--- @field opts my.win.cursor.motion.line.Opts
--- @field data table

--- @class my.win.cursor.motion.create_line_motion.Config
--- @field col integer|fun(item:{row:integer,col:integer,line:string}, ctx: my.win.cursor.motion.create_line_motion.Config.Col.Context): integer Specify the byte position where the motion should land on the target line.
--- @field prepare? table|fun(ev: {win:integer,buf:integer,opts: my.win.cursor.motion.line.Opts}): table

--- @class my.win.cursor.motion.create_line_motion.internal.Config
--- @field get_col fun(item: {row:integer,col:integer,line:string}, ctx: my.win.cursor.motion.create_line_motion.Config.Col.Context): integer
--- @field get_ctx fun(ev: {win:integer,buf:integer,opts:my.win.cursor.motion.line.Opts}): my.win.cursor.motion.create_line_motion.Config.Col.Context
