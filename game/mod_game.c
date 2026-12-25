#include <rlu/rlu.h>
#include "modules.h"
#include "data.h"
#include "map.h"
#include "score.h"
#include "atmos.h"
#include "drop.h"
#include "drop_manager.h"

#define PLAYER_DEFAULT_SPEED 420
#define PLAYER_SIZE 25
#define ENEMY_SIZE 35
#define ENEMIES_MAX 32
#define ENEMY_HEALTHBAR_MIN_HP 10
#define ENEMY_HEALTHBAR_HEIGHT 10
#define TEXT_FONTSIZE 30
#define MODE_COUNT 3 /* Number of total modes. This isn't a great way to label this */

#define ENCOUNTER_DEFAULT -1
#define PLAYER_DAMAGE_DEFAULT 1
#define TROUBLE_MODE_MULT_DEFAULT 2

static void draw_health(int player_number, int hp);
static void draw_enemy_health(const enemy_data *ed);
static void draw_mode(int do_draw, const char *text, int height);
static void draw_bullet_name(const char *name, int level);

static void encounter_clear(void);
static void encounter_next(void);
static bool encounter_done(void);

static void player_new(player_data *self);
static void player_del(player_data *self);
static bool player_eat_drop(player_data *self, item_drop drop);
static void enemy_new(enemy_data *self, encounter *enc);
static void enemy_del(enemy_data *self);
static void detonations_cleanup(void);
static void detonations_update(void);
static void detonations_init(void);
static void detonation_cb1(ko *self, so *object);
static void detonation_cb2(ko *self, so *object);
static void enemy_detonate(enemy_data *self);

static size_t roundno = 0;
static struct game_message game_data;
static int encounterndx = ENCOUNTER_DEFAULT;
static double encounter_starttime = 0.0;
static int enemy_count = 0; // number of loaded enemies
static int screen_height = 0;
static int screen_width = 0;
static double now = 0.0;
static bool gamewon = false;
static bool gamelost = false;
static int player_damage_mult = 1;

static enemy_data enemies[ENEMIES_MAX];
static bool detonation_keys[ENEMIES_MAX];
static ko *detonation_objects[ENEMIES_MAX];
static bool use_detonations = true;

static enemy_move_lookup move_lookup[] = {
	{"down", enemy_move_down},
	{"downleft", enemy_move_downleft},
	{"downright", enemy_move_downright},
	{"downsin", enemy_move_downsin},
	{"downcos", enemy_move_downcos},
	{"downstop", enemy_move_downstop},
	{"horzright", enemy_move_horzright},
	{"horzleft", enemy_move_horzleft},
	{"horzrightstop", enemy_move_horzrightstop},
	{"horzleftstop", enemy_move_horzleftstop},
	{"track", enemy_move_track},
	{"downstoptrack", enemy_move_downstoptrack},
	{"downstoptrack_l", enemy_move_downstoptrack_l},
	{"downstoptrack_r", enemy_move_downstoptrack_r},
	{NULL, NULL}
};

static player_data player;
static texture_manager texman;
static anim_man *animan;
static encounter **encounters;

void game_init(void)
{
	struct MapHeader header;

	encounter_clear();
	screen_height = GetScreenHeight();
	screen_width = GetScreenWidth();
	now = GetTime();
	encounterndx = ENCOUNTER_DEFAULT;
	gamewon = false;
	gamelost = false;

	if (game_data.trouble_mode) {
		player_damage_mult = TROUBLE_MODE_MULT_DEFAULT;
	}
	else {
		player_damage_mult = 1;
	}

	roundno = 0;

	texture_man_new(&texman);
	animan = anim_man_new();
	player_new(&player);
	detonations_init();
	drop_manager_init();

	if (game_data.mapdir[0] == 0) {
		char file[256];
		snprintf(file, sizeof(file), "%s/%s", DATA_MAPS_DIR, DATA_ASSET_MAP);
		encounters = map_init(file, &header);
	}
	else {
		encounters = map_init(game_data.mapdir, &header);
	}

	score_init();
	atmos_init(header.atmosphere);
	// TODO: header.music...

	if (game_data.endless_mode) {
		msg_default("%s ACTIVATED", "ENDLESS MODE");
	}
	if (game_data.trouble_mode) {
		msg_default("%s ACTIVATED", "2x TROUBLE MODE");
	}
	if (game_data.god_mode) {
		msg_default("%s ACTIVATED", "GOD MODE");
	}
}

void game_cleanup(void)
{
	int i;
	drop_manager_cleanup();
	detonations_cleanup();
	player_del(&player);
	for (i = 0; i < enemy_count; i++) {
		enemy_del(&enemies[i]);
	}
	anim_man_del(animan);
	texture_man_del(&texman);

	encounter_clear();
	map_cleanup();
	atmos_cleanup();
}

void game_update(void)
{
	size_t i;
	float dir0, dir1, dir;

	screen_width = GetScreenWidth();
	screen_height = GetScreenHeight();
	now = GetTime();

	anim_man_update(animan);

	// move player
	if (!gamelost) {
		rlu_input_prescan(0);
		dir0 = rlu_input_axis(0, RLU_KEY_STICK_LEFT_X);
		dir1 = rlu_input_axis(0, RLU_KEY_STICK_RIGHT_X);
		dir = dir0 + dir1;
		if (dir > 1.f) dir = 1.f;
		if (dir < -1.f) dir = -1.f;

		if (dir < 0) {
			if ((player.x >= player.width / 2)) {
				player.x += (GetFrameTime() * player.speed * dir);
				if (player.x < player.width / 2) {
					player.x = player.width / 2;
				}
			}
			else {
				player.x = player.width / 2;
			}
		}
		else if (dir > 0)
		{
			if (player.x + player.width / 2 <= screen_width) {
				player.x += (GetFrameTime() * player.speed * dir);
				if (player.x + player.width / 2 > screen_width) {
					player.x = screen_width - player.width / 2;
				}
			}
			else {
				player.x = screen_width - player.width / 2;
			}
		}

		dir0 = rlu_input_axis(0, RLU_KEY_STICK_LEFT_Y);
		dir1 = rlu_input_axis(0, RLU_KEY_STICK_RIGHT_Y);
		dir = dir0 + dir1;
		if (dir > 1.f) dir = 1.f;
		if (dir < -1.f) dir = -1.f;

		if (dir < 0) {
			if ((player.y >= player.height / 2)) {
				player.y += (GetFrameTime() * player.speed * dir);
				if (player.y < player.height / 2) {
					player.y = player.height / 2;
				}
			}
			else {
				player.y = player.height / 2;
			}
		}
		else if (dir > 0)
		{
			if (player.y + player.height / 2 <= screen_height) {
				player.y += (GetFrameTime() * player.speed * dir);
				if (player.y + player.height / 2 > screen_height) {
					player.y = screen_height - player.height / 2;
				}
			}
			else {
				player.y = screen_height - player.height / 2;
			}
		}

		if (player.x + player.width > screen_width + player.width / 2) {
			player.x = screen_width - player.width / 2;
		}
		else if (player.x < player.width / 2) {
			player.x = player.width / 2;
		}
	}

	if (IsKeyPressed(KEY_R)) {
		context_switch("GAME");
	}
	if (IsKeyPressed(KEY_ENTER)) {
		context_push("PAUSE");
	}

	if      (IsKeyPressed(KEY_ONE))   player_eat_drop(&player, drop_bullet(BULLET_PLAYER_STRAIGHT));
	else if (IsKeyPressed(KEY_TWO))   player_eat_drop(&player, drop_bullet(BULLET_PLAYER_LEFT));
	else if (IsKeyPressed(KEY_THREE)) player_eat_drop(&player, drop_bullet(BULLET_PLAYER_RIGHT));
	else if (IsKeyPressed(KEY_FOUR))  player_eat_drop(&player, drop_bullet(BULLET_PLAYER_SPIN));
	else if (IsKeyPressed(KEY_FIVE))  player_eat_drop(&player, drop_bullet(BULLET_PLAYER_FLOWER));
	else if (IsKeyPressed(KEY_SIX))   player_eat_drop(&player, drop_bullet(BULLET_PLAYER_SIN));
	else if (IsKeyPressed(KEY_SEVEN)) player_eat_drop(&player, drop_bullet(BULLET_PLAYER_SIN_WIDE));
	else if (IsKeyPressed(KEY_EIGHT)) player_eat_drop(&player, drop_bullet(BULLET_PLAYER_COS));
	else if (IsKeyPressed(KEY_NINE))  player_eat_drop(&player, drop_bullet(BULLET_PLAYER_COS_WIDE));
	else if (IsKeyPressed(KEY_ZERO))  player_eat_drop(&player, drop_bullet(BULLET_PLAYER_BIG));
	else if (IsKeyPressed(KEY_MINUS)) player_eat_drop(&player, drop_bullet(BULLET_PLAYER_BEAM));
	else if (IsKeyPressed(KEY_EQUAL)) player_eat_drop(&player, drop_bullet(BULLET_PLAYER_PARABOLA));

	if (IsKeyPressed(KEY_PERIOD)) {
		player.level += 1;
	}
	else if (IsKeyPressed(KEY_COMMA)) {
		if (player.level - 1 >= 0) {
			player.level -= 1;
		}
	}

	// move it after the player tries to eat the last frame instance
	if (player_eat_drop(&player, drop_manager_pickup(&player))) {
		score_increase_points();
	}
	drop_manager_update();

	/*if (IsGamepadAvailable(0)) {
		if (GetGamepadButtonPressed() != -1) DrawText(TextFormat("DETECTED BUTTON: %i", GetGamepadButtonPressed()), 10, 430, 10, RED);
		else DrawText("DETECTED BUTTON: NONE", 10, 430, 10, GRAY);
	}*/

	// always shooting unless the game is lost
	if (gamelost == false) {
		if (now - player.lastshottime > player.shotperiod) {
			player.shoot(player.x, player.y, player.level);
			player.lastshottime = now;
		}
	}

	if (encounter_done()) {
		if (encounterndx > -1) {
			player_eat_drop(&player, drop_level(1));
		}
		encounter_next();
	}

	// move enemies
	for (i = 0; i < ARRAY_SIZE(enemies); i++) {
		if (enemies[i].hp <= 0) {
			enemies[i].y = 20000; // wayyyyy off screen, probably
			continue;
		}
		else if (
			(enemies[i].y > screen_height + 5 * enemies[i].height) ||
			(enemies[i].y < -5 * enemies[i].height) ||
			(enemies[i].x > screen_width + 5 * enemies[i].width) ||
			(enemies[i].x < -5 * enemies[i].width)
		)
		{
			enemies[i].hp = 0;
		}
		else if (now - encounter_starttime > enemies[i].spawntime) {
			enemies[i].move(&enemies[i]);

			// shoot because loaded
			if (now - enemies[i].lastshottime > enemies[i].shotperiod) {
				enemies[i].shoot(enemies[i].x, enemies[i].y, enemies[i].level);
				enemies[i].lastshottime = now;
			}

			Rectangle enemy_rec = {
				(float)(enemies[i].x - enemies[i].width / 2),
				(float)(enemies[i].y - enemies[i].height / 2),
				(float)enemies[i].width,
				(float)enemies[i].height
			};
			Rectangle player_rec = {
				(float)(player.x - player.width / 2),
				(float)(player.y - player.height / 2),
				(float)player.width,
				(float)player.height
			};
			if (CheckCollisionRecs(enemy_rec, player_rec)) {
				if (now - player.lasttouchtime > 1.f) {
					player.lasttouchtime = now;
					player_took_damage(&player);
				}
			}
		}
	}

	bullet_update();
	atmos_update();

	if (player.hp <= 0) {
		gamelost = true;
		player.y = 10000;
	}

	if (gamewon || gamelost) {
		struct hiscore_message msg = {
			.won = gamewon && !gamelost,
			.score = score_get(),
		};
		(void)snprintf(msg.scorefile, sizeof(msg.scorefile), "%s", game_data.mapdir);

		// replace .mg with .sc for the score file
		char *p = strstr(msg.scorefile, DATA_MAPS_EXT);
		if (p) {
			(void)snprintf(p, sizeof(DATA_SCORE_EXT), "%s", DATA_SCORE_EXT);
		}

		hiscore_conf(&msg);
		context_push("HISCORE");
	}
}

void game_draw(void)
{
	static char round[64];
	int i;

	//DrawFPS(20, 20);
	atmos_draw();
	bullet_draw();
	drop_manager_draw();
	detonations_update();
	detonations_update();

	for (i = 0; i < enemy_count; i++) {
		if (enemies[i].hp >= 0 && (now - encounter_starttime >= enemies[i].spawntime)) {
			so_set_pos(enemies[i].object, enemies[i].x - enemies[i].width / 2, enemies[i].y - enemies[i].height / 2);
			so_draw(enemies[i].object);
			draw_enemy_health(&enemies[i]);
		}
	}

	if (gamelost == false) {
		so_set_pos(player.object, player.x - player.width / 2, player.y - player.height / 2);
		so_draw(player.object);
	}

	// top left
	draw_health(0, player.hp);

	// top right
	snprintf(round, sizeof(round), "Round %zu", roundno);
	DrawText(round, screen_width - 5 - MeasureText(round, TEXT_FONTSIZE), 5, TEXT_FONTSIZE, WHITE);
	DrawText(score_get_string(), screen_width - 5 - MeasureText(score_get_string(), TEXT_FONTSIZE), 40, TEXT_FONTSIZE, WHITE);
	DrawText(score_get_multiplier(), screen_width - 5 - MeasureText(score_get_multiplier(), TEXT_FONTSIZE), 75, TEXT_FONTSIZE, WHITE);

	// bottom right
	i = MODE_COUNT;
	draw_mode(game_data.god_mode, "INVINCIBLE", i -= game_data.god_mode);
	draw_mode(game_data.trouble_mode, "2x TROUBLE", i -= game_data.trouble_mode);
	draw_mode(game_data.endless_mode, "ENDLESS", i -= game_data.endless_mode);

	draw_bullet_name(&player.shoot_name[sizeof("player_bullet")], player.level);
}

void game_conf(struct game_message *msg)
{
	assert(msg);

	snprintf(game_data.mapdir, sizeof(game_data.mapdir), "%s", msg->mapdir);
	game_data.endless_mode = msg->endless_mode;
	game_data.trouble_mode = msg->trouble_mode;
	game_data.god_mode = msg->god_mode;
	game_data.playership = msg->playership;
}

static void draw_health(int player_number, int hp)
{
	static char health[128];

	/**
	 * Bar
	 * It takes up 3/4 of the width of the screen.
	 * Let's say that
	 * - max width represents 30. Clamp higher HP for this width
	 * - half to max to green
	 * - quarter to half is yellow
	 * - below quarter is red
	 */

	const int y = 5 + player_number * TEXT_FONTSIZE;

	Color c = (hp >= 30/2) ? GREEN : (hp >= 30/4) ? YELLOW : RED;
	c.a = 100; // some transparency
	const int width = (screen_width * 3.0f / 4.0f) * (min(hp, 30) / 30.0f);

	DrawRectangle(5, y, width, TEXT_FONTSIZE, c);

	// text
	snprintf(health, sizeof(health), "HP %d", hp);
	DrawText(health, 5, y, TEXT_FONTSIZE, WHITE);
}

// health bar
static void draw_enemy_health(const enemy_data *ed)
{
	int bar_x;
	int bar_y;
	int fill_width;
	Color fg;

	assert(ed);
	if (ed->indestructible || ed->max_hp <= ENEMY_HEALTHBAR_MIN_HP) {
		return;
	}

	// only draw for enemies currently on screen
	if (ed->x + ed->width / 2 < 0 || ed->x - ed->width / 2 > screen_width ||
	    ed->y + ed->height / 2 < 0 || ed->y - ed->height / 2 > screen_height) {
		return;
	}

	bar_x = ed->x - ed->width / 2;
	bar_y = ed->y - ed->height / 2 - ENEMY_HEALTHBAR_HEIGHT / 2;
	if (bar_y < 0) {
		bar_y = 0;
	}

	fill_width = 0;
	if (ed->hp > 0) {
		fill_width = (int)((float)ed->width * ((float)ed->hp / (float)ed->max_hp));
		if (fill_width < 1) {
			fill_width = 1;
		}
		else if (fill_width > ed->width) {
			fill_width = ed->width;
		}
	}

	fg = GREEN;
	fg.a = 200;

	DrawRectangle(bar_x, bar_y, ed->width, ENEMY_HEALTHBAR_HEIGHT, BLACK);
	if (fill_width > 0) {
		DrawRectangle(bar_x, bar_y, fill_width, ENEMY_HEALTHBAR_HEIGHT, fg);
	}
}

static void draw_mode(int do_draw, const char *text, int height)
{
	if (!do_draw)
	{
		return;
	}

	/* bottom right */
	DrawText(
		text,
		screen_width - 5 - MeasureText(text, TEXT_FONTSIZE),
		screen_height - (MODE_COUNT - height) * TEXT_FONTSIZE,
		TEXT_FONTSIZE,
		WHITE);
}

static void draw_bullet_name(const char *name, int level)
{
	static char shoot[128];

	// bottom left
	snprintf(shoot, sizeof(shoot), "%s: %d", name, level);
	DrawText(shoot, 5, screen_height - TEXT_FONTSIZE - 5, TEXT_FONTSIZE, WHITE);
}

static void encounter_clear(void)
{
	;
}

static void encounter_next(void)
{
	encounter *enc;

	// map wasn't loaded properly, so do nothing
	if (!encounters) {
		return;
	}

	encounter_starttime = now;
	enemy_count = 0;
	(void)memset(enemies, 0, sizeof(enemies));

	// we done
	if (encounters[encounterndx + 1] == NULL) {
		if (game_data.endless_mode) {
			encounterndx = ENCOUNTER_DEFAULT;
		}
		else {
			// clear bullets on win, remove those enemy bullets!
			if (gamewon == false) {
				bullet_clear();
			}
			gamewon = true;
			return;
		}
	}

	// TODO: Can you shoot an enemy who isn't showing up yet? Sort of, they are just not moving
	bullet_init(1);

	// no free lunch
	if (!game_data.god_mode) {
		score_increase_multiplier();
	}

	roundno++;
	bullet_track_hittable_player(&player);
	encounterndx++;
	for (enc = encounters[encounterndx];
	    enc->definition != NULL;
	    enc++)
	{
		if (enemies[enemy_count].object) {
			enemy_del(&enemies[enemy_count]);
		}
		enemy_new(&enemies[enemy_count], enc);
		bullet_track_hittable_enemy(&enemies[enemy_count]);
		enemy_count++;
	}
}

static bool encounter_done(void)
{
	int i;
	bool has_combat_enemies = false;

	if (encounterndx == -1) {
		return true;
	}

	for (i = 0; i < enemy_count; i++) {
		if (!enemies[i].is_debris) {
			has_combat_enemies = true;
			break;
		}
	}

	// below screen or <= 0 hp means dead; when combat enemies are present,
	// lingering/stationary debris does not block finishing the round
	for (i = 0; i < enemy_count; i++) {
		if (has_combat_enemies && enemies[i].is_debris) {
			continue;
		}
		if (enemies[i].hp > 0) {
			return false;
		}
	}
	return true;
}

void player_took_damage(player_data *pd)
{
	assert(pd);

	if (!game_data.god_mode) {
		score_decrease_multiplier();
		pd->hp -= PLAYER_DAMAGE_DEFAULT * player_damage_mult;
	}
}

void enemy_took_damage(enemy_data *ed)
{
	assert(ed);
	if (ed->is_debris) {
		if (!ed->indestructible) {
			ed->hp -= 1;
		}
		return;
	}

	score_increase_points();
	ed->hp -= 1;

	if (game_data.trouble_mode) {
		score_increase_points();
	}
}

void enemy_took_death(enemy_data *ed)
{
	assert(ed);
	score_increase_points();
	score_increase_points();

	if (game_data.trouble_mode) {
		score_increase_points();
		score_increase_points();
	}

	drop_manager_dropit(ed);
	enemy_detonate(ed);
}

enemy_move_func lookup_enemy_move(char *name)
{
	int i;
	assert(name);
	for (i = 0; move_lookup[i].name != NULL; i++) {
		if (strcmp(name, move_lookup[i].name) == 0) {
			return move_lookup[i].move;
		}
	}
	return NULL;
}

static void player_new(player_data *self)
{
	item_drop shooter_drop;
	char buf[256];
	Texture2D *tex;
	assert(self);

	//(void)snprintf(buf, sizeof(buf), "%s", game_data.playership);
	self->x = screen_width / 2;
	self->y = screen_height * 3 / 4;

	switch (game_data.playership) {
	default:
		game_data.playership = 0;
		// fallthrough
	case 0:
		shooter_drop = drop_bullet(BULLET_PLAYER_STRAIGHT);
		self->hp = 30;
		self->speed = PLAYER_DEFAULT_SPEED;
		break;
	case 1:
		shooter_drop = drop_bullet(BULLET_PLAYER_PARABOLA);
		self->hp = 40;
		self->speed = PLAYER_DEFAULT_SPEED * 1.2;
		break;
	case 2:
		shooter_drop = drop_bullet(BULLET_PLAYER_SIN);
		self->hp = 40;
		self->speed = PLAYER_DEFAULT_SPEED;
		break;
	case 3:
		shooter_drop = drop_bullet(BULLET_PLAYER_SPIN);
		self->hp = 25;
		self->speed = PLAYER_DEFAULT_SPEED * 1.1;
		break;
	case 4:
		shooter_drop = drop_bullet(BULLET_PLAYER_BIG);
		self->hp = 45;
		self->speed = PLAYER_DEFAULT_SPEED * 0.75;
		break;
	case 5:
		shooter_drop = drop_bullet(BULLET_PLAYER_BEAM);
		self->hp = 15;
		self->speed = PLAYER_DEFAULT_SPEED * 1.25;
		break;
	}

	self->level = 0;
	(void)snprintf(buf, sizeof(buf), "%s/%s%d.png", context_get_skindir(), "default_player", game_data.playership);
	self->shoot = bullet_lookup_shoot((char *)drop_to_string(&shooter_drop));
	(void)snprintf(self->shoot_name, sizeof(self->shoot_name), "%s", drop_to_string(&shooter_drop));
	self->shotperiod = bullet_lookup_timeout(self->shoot);

	tex = texture_man_load_or_default(&texman, buf, PLAYER_SIZE, PLAYER_SIZE, BLUE);
	self->width = tex->width;
	self->height = tex->height;
	self->object = so_new(
		anim_man_load(
			animan,
			tex,
			1,
			1
		)
	);
}

static void player_del(player_data *self)
{
	assert(self);
	if (self->object) {
		so_del(self->object);
		self->object = NULL;
	}
}

static bool player_eat_drop(player_data *self, item_drop drop)
{
	char *tmp;
	assert(self);
	switch (drop.type) {
	case DROP_NONE:
		return false;
	case DROP_LEVEL:
		self->level += drop.spec.level_amount;
		return true;
	case DROP_BULLET:
		tmp = (char *)drop_to_string(&drop);
		self->shoot = bullet_lookup_shoot(tmp);
		(void)snprintf(self->shoot_name, sizeof(self->shoot_name), "%s", tmp);
		self->shotperiod = bullet_lookup_timeout(self->shoot);
		return true;
	case DROP_HEALTH:
		self->hp += drop.spec.health_amount;
		return true;
	case DROP_SPEED:
		self->speed += drop.spec.speed_amount;
		return true;
	default:
		msg_assert(0, "Invalid path");
	}
	return false;
}

static void enemy_new(enemy_data *self, encounter *enc)
{
	Texture2D *tex;
	assert(self);
	assert(enc);

	self->shoot = enc->definition->shoot;
	self->move = enc->definition->move;
	self->x = (int)(enc->x * (float)screen_width);
	self->y = (int)(enc->y * (float)screen_width);
	self->width = enc->definition->width;
	self->height = enc->definition->height;
	self->hp = enc->definition->hp;
	self->max_hp = enc->definition->hp;
	self->level = enc->definition->level;
	memcpy(&self->meta, &enc->definition->meta, sizeof(self->meta));
	self->speed = enc->definition->speed;
	self->shotperiod = bullet_lookup_timeout(enc->definition->shoot);
	self->spawntime = enc->spawntime;
	self->is_debris = enc->definition->is_debris;
	self->indestructible = enc->definition->indestructible;

	tex = texture_man_load_or_default(
		&texman,
		enc->definition->pngname,
		self->width,
		self->height,
		self->is_debris ? DARKGRAY : RED
	);
	self->width = tex->width;
	self->height = tex->height;

	assert(enc->definition->pngname);
	self->object = so_new(
		anim_man_load(
			animan,
			tex,
			1,
			1
		)
	);
}

static void enemy_del(enemy_data *self)
{
	assert(self);
	if (self->object) {
		so_del(self->object);
		self->object = NULL;
	}
}

// ENEMY MOVE FUNCS ///////////////////////////////////////////////////////////

void enemy_move_down(struct enemy_data_tag *en)
{
	en->y += en->speed;
}

void enemy_move_downleft(struct enemy_data_tag *en)
{
	en->y += en->speed / 2;
	en->x -= en->speed / 2;
}

void enemy_move_downright(struct enemy_data_tag *en)
{
	en->y += en->speed / 2;
	en->x += en->speed / 2;
}

void enemy_move_downsin(struct enemy_data_tag *en)
{
	en->y += en->speed;
	en->x += fast_fsinf(now);
}

void enemy_move_downcos(struct enemy_data_tag *en)
{
	en->y += en->speed;
	en->x += fast_fcosf(now);
}

void enemy_move_downstop(struct enemy_data_tag *en)
{
	if (en->_timestamp == 0.f) {
		en->_timestamp = now;
	}

	if (now - en->_timestamp < en->meta.downstop) {
		en->y += en->speed;
	}
}

void enemy_move_horzright(struct enemy_data_tag *en)
{
	en->x += en->speed;
}

void enemy_move_horzleft(struct enemy_data_tag *en)
{
	en->x -= en->speed;
}

void enemy_move_horzrightstop(struct enemy_data_tag *en)
{
	if (en->_timestamp == 0.f) {
		en->_timestamp = now;
	}

	if (now - en->_timestamp < en->meta.horzrightstop) {
		en->x += en->speed;
	}
}

void enemy_move_horzleftstop(struct enemy_data_tag *en)
{
	if (en->_timestamp == 0.f) {
		en->_timestamp = now;
	}

	if (now - en->_timestamp < en->meta.horzleftstop) {
		en->x -= en->speed;
	}
}

static void track_player_x(struct enemy_data_tag *en, int offset)
{
	int min_x = en->width / 2;
	int max_x = screen_width - en->width / 2;
	int target_x = player.x + offset;
	int step = (int)en->speed;

	if (step < 1) {
		step = 1;
	}
	if (target_x < min_x) {
		target_x = min_x;
	}
	else if (target_x > max_x) {
		target_x = max_x;
	}

	if (en->x < target_x) {
		en->x += step;
		if (en->x > target_x) {
			en->x = target_x;
		}
	}
	else if (en->x > target_x) {
		en->x -= step;
		if (en->x < target_x) {
			en->x = target_x;
		}
	}
}

static void move_downstop_then_track(struct enemy_data_tag *en, int offset)
{
	if (en->_timestamp == 0.f) {
		en->_timestamp = now;
	}

	if (now - en->_timestamp < en->meta.downstoptrack) {
		en->y += en->speed;
	}
	else {
		track_player_x(en, offset);
	}
}

void enemy_move_track(struct enemy_data_tag *en)
{
	track_player_x(en, 0);
}

void enemy_move_downstoptrack(struct enemy_data_tag *en)
{
	move_downstop_then_track(en, 0);
}

void enemy_move_downstoptrack_l(struct enemy_data_tag *en)
{
	move_downstop_then_track(en, -72);
}

void enemy_move_downstoptrack_r(struct enemy_data_tag *en)
{
	move_downstop_then_track(en, 72);
}

static void detonations_cleanup(void)
{
	size_t i;
	if (!use_detonations) {
		return;
	}

	for (i = 0; i < ARRAY_SIZE(detonation_objects); i++) {
		ko_del(detonation_objects[i]);
	}
	memset(&detonation_keys, 0, sizeof(detonation_keys));
}

static void detonations_update(void)
{
	size_t i;
	if (!use_detonations) {
		return;
	}

	for (i = 0; i < ARRAY_SIZE(detonation_objects); i++) {
		ko_update(detonation_objects[i]);
	}
}

static void detonations_init(void)
{
	char path[128];
	Texture2D *explosion;
	so *s;
	ko *k;
	size_t i;

	snprintf(path, sizeof(path), "%s/%s", context_get_skindir(), "explosion.png");
	if (!FileExists(path)) {
		use_detonations = false;
		return;
	}

	memset(detonation_keys, 0, sizeof(detonation_keys));
	explosion = texture_man_load(&texman, path);
	for (i = 0; i < ARRAY_SIZE(detonation_objects); i++) {
		s = so_new_own(anim_new(explosion, 4, 4));
		// set off screen to start with
		so_set_pos(s, screen_width + 20000, 0);
		k = detonation_objects[i] = ko_new();
		ko_add(k, NULL, detonation_cb1, &detonation_keys[i]);
		ko_add_rate(k, s, detonation_cb2, NULL, 10);
	}
}

static void detonation_cb1(ko *self, so *object)
{
	// do nothing, ko_set_key is tied to detonation_keys
	(void)self;
	(void)object;
}

static void detonation_cb2(ko *self, so *object)
{
	(void)object;

	// animate explosion then move off screen
	if (ko_get_frame(self) >= ko_get_max_frames(self)) {
		ko_set_key(self, true);
		ko_set_pos(self, screen_width + 20000, 0);
	}
}

static void enemy_detonate(enemy_data *self)
{
	size_t i;
	assert(self);

	// get index of the enemy, relating to detonation keys
	if (use_detonations) {
		i = (self - enemies);
		ko_set_pos(detonation_objects[i], self->x, self->y);
		detonation_keys[i] = true;
	}
}
