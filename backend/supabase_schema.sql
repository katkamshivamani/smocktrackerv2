-- SmokeTrace AI ORM schema for Supabase PostgreSQL.

-- Tables are used by the server-side FastAPI service; browser roles have no access.

CREATE TABLE IF NOT EXISTS fire_observations (
	id VARCHAR(64) NOT NULL, 
	district_id VARCHAR(64) NOT NULL, 
	district_name VARCHAR(128) NOT NULL, 
	latitude FLOAT NOT NULL, 
	longitude FLOAT NOT NULL, 
	frp FLOAT, 
	confidence VARCHAR(16) NOT NULL, 
	cluster_id INTEGER, 
	observation_time TIMESTAMP WITH TIME ZONE NOT NULL, 
	generated_time TIMESTAMP WITH TIME ZONE NOT NULL, 
	data_quality_status VARCHAR(32) NOT NULL, 
	tick_number INTEGER NOT NULL, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_fire_obs_time ON fire_observations (observation_time);

CREATE INDEX IF NOT EXISTS ix_fire_observations_district_id ON fire_observations (district_id);

CREATE TABLE IF NOT EXISTS historical_editions (
	id SERIAL NOT NULL, 
	edition_number INTEGER NOT NULL, 
	headline VARCHAR(256) NOT NULL, 
	summary TEXT NOT NULL, 
	max_severity_level INTEGER NOT NULL, 
	is_quiet_day BOOLEAN NOT NULL, 
	scenario VARCHAR(64) NOT NULL, 
	tick_number INTEGER NOT NULL, 
	active_incidents_count INTEGER NOT NULL, 
	sensors_reporting INTEGER NOT NULL, 
	sensors_total INTEGER NOT NULL, 
	avg_pm25 FLOAT, 
	avg_pm10 FLOAT, 
	watchlist JSON NOT NULL, 
	diff_summary JSON NOT NULL, 
	severity_config JSON NOT NULL, 
	notes TEXT NOT NULL, 
	published_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX IF NOT EXISTS ix_historical_editions_edition_number ON historical_editions (edition_number);

CREATE TABLE IF NOT EXISTS live_time_slot_logs (
	id SERIAL NOT NULL, 
	recorded_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	date_str VARCHAR(16) NOT NULL, 
	slot_hour INTEGER NOT NULL, 
	slot_label VARCHAR(16) NOT NULL, 
	region VARCHAR(64) NOT NULL, 
	total_detections INTEGER NOT NULL, 
	total_clusters INTEGER NOT NULL, 
	aq_stations INTEGER NOT NULL, 
	anomalies_count INTEGER NOT NULL, 
	incidents_count INTEGER NOT NULL, 
	incidents_json JSON NOT NULL, 
	providers_status JSON NOT NULL, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_live_time_slot_logs_date_str ON live_time_slot_logs (date_str);

CREATE INDEX IF NOT EXISTS ix_live_time_slot_logs_recorded_at ON live_time_slot_logs (recorded_at);

CREATE INDEX IF NOT EXISTS ix_live_time_slot_logs_slot_hour ON live_time_slot_logs (slot_hour);

CREATE TABLE IF NOT EXISTS pipeline_logs (
	id SERIAL NOT NULL, 
	logged_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	provider VARCHAR(32) NOT NULL, 
	region VARCHAR(64) NOT NULL, 
	status VARCHAR(32) NOT NULL, 
	latency_ms FLOAT, 
	records_count INTEGER NOT NULL, 
	latest_observation_at TIMESTAMP WITH TIME ZONE, 
	delay_hours FLOAT, 
	error TEXT, 
	details TEXT, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_pipeline_logs_logged_at ON pipeline_logs (logged_at);

CREATE INDEX IF NOT EXISTS ix_pipeline_logs_provider ON pipeline_logs (provider);

CREATE TABLE IF NOT EXISTS simulation_scenarios (
	id VARCHAR(64) NOT NULL, 
	name VARCHAR(128) NOT NULL, 
	description TEXT NOT NULL, 
	default_intensity FLOAT NOT NULL, 
	config_json JSON NOT NULL, 
	PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS simulation_state (
	id INTEGER NOT NULL, 
	status VARCHAR(32) NOT NULL, 
	scenario VARCHAR(64) NOT NULL, 
	seed INTEGER NOT NULL, 
	intensity FLOAT NOT NULL, 
	speed_multiplier FLOAT NOT NULL, 
	tick_interval_seconds FLOAT NOT NULL, 
	tick_count INTEGER NOT NULL, 
	simulated_time TIMESTAMP WITH TIME ZONE NOT NULL, 
	last_tick_at TIMESTAMP WITH TIME ZONE, 
	alert_radius_km FLOAT NOT NULL, 
	ml_status VARCHAR(32) NOT NULL, 
	PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS synthetic_sensors (
	id VARCHAR(64) NOT NULL, 
	name VARCHAR(128) NOT NULL, 
	district_id VARCHAR(64) NOT NULL, 
	district_name VARCHAR(128) NOT NULL, 
	neighbourhood VARCHAR(128) NOT NULL, 
	latitude FLOAT NOT NULL, 
	longitude FLOAT NOT NULL, 
	sensor_type VARCHAR(32) NOT NULL, 
	operational_status VARCHAR(32) NOT NULL, 
	data_quality_status VARCHAR(32) NOT NULL, 
	baseline_pm25 FLOAT NOT NULL, 
	baseline_pm10 FLOAT NOT NULL, 
	is_enabled BOOLEAN NOT NULL, 
	last_reading_at TIMESTAMP WITH TIME ZONE, 
	created_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_synthetic_sensors_district_id ON synthetic_sensors (district_id);

CREATE TABLE IF NOT EXISTS synthetic_users (
	id VARCHAR(64) NOT NULL, 
	display_name VARCHAR(128) NOT NULL, 
	district_id VARCHAR(64) NOT NULL, 
	neighbourhood VARCHAR(128) NOT NULL, 
	latitude FLOAT NOT NULL, 
	longitude FLOAT NOT NULL, 
	alert_radius_km FLOAT NOT NULL, 
	vulnerability_group VARCHAR(64) NOT NULL, 
	created_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_synthetic_users_district_id ON synthetic_users (district_id);

CREATE INDEX IF NOT EXISTS ix_synthetic_users_neighbourhood ON synthetic_users (neighbourhood);

CREATE TABLE IF NOT EXISTS edition_snapshots (
	id SERIAL NOT NULL, 
	edition_id INTEGER NOT NULL, 
	incident_id VARCHAR(64) NOT NULL, 
	title VARCHAR(256) NOT NULL, 
	category VARCHAR(32) NOT NULL, 
	district_name VARCHAR(128) NOT NULL, 
	neighbourhood VARCHAR(128) NOT NULL, 
	latitude FLOAT NOT NULL, 
	longitude FLOAT NOT NULL, 
	severity_level INTEGER NOT NULL, 
	severity_label VARCHAR(32) NOT NULL, 
	priority_score FLOAT NOT NULL, 
	status VARCHAR(32) NOT NULL, 
	explanation TEXT NOT NULL, 
	figures JSON NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(edition_id) REFERENCES historical_editions (id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS ix_edition_snapshots_edition_id ON edition_snapshots (edition_id);

CREATE INDEX IF NOT EXISTS ix_edition_snapshots_incident_id ON edition_snapshots (incident_id);

CREATE TABLE IF NOT EXISTS environmental_readings (
	id VARCHAR(64) NOT NULL, 
	sensor_id VARCHAR(64) NOT NULL, 
	district_id VARCHAR(64) NOT NULL, 
	timestamp TIMESTAMP WITH TIME ZONE NOT NULL, 
	observation_time TIMESTAMP WITH TIME ZONE NOT NULL, 
	generated_time TIMESTAMP WITH TIME ZONE NOT NULL, 
	pm25 FLOAT, 
	pm10 FLOAT, 
	aqi INTEGER, 
	temperature FLOAT, 
	humidity FLOAT, 
	wind_speed FLOAT, 
	wind_direction FLOAT, 
	data_quality_status VARCHAR(32) NOT NULL, 
	tick_number INTEGER NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(sensor_id) REFERENCES synthetic_sensors (id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS ix_readings_district_time ON environmental_readings (district_id, observation_time);

CREATE INDEX IF NOT EXISTS ix_readings_sensor_time ON environmental_readings (sensor_id, observation_time);

CREATE TABLE IF NOT EXISTS incidents (
	id VARCHAR(64) NOT NULL, 
	title VARCHAR(256) NOT NULL, 
	category VARCHAR(32) NOT NULL, 
	district_id VARCHAR(64) NOT NULL, 
	district_name VARCHAR(128) NOT NULL, 
	neighbourhood VARCHAR(128) NOT NULL, 
	latitude FLOAT NOT NULL, 
	longitude FLOAT NOT NULL, 
	severity_level INTEGER NOT NULL, 
	severity_label VARCHAR(32) NOT NULL, 
	priority_score FLOAT NOT NULL, 
	status VARCHAR(32) NOT NULL, 
	recovery_status VARCHAR(32) NOT NULL, 
	primary_sensor_id VARCHAR(64), 
	related_sensor_ids JSON NOT NULL, 
	factor_breakdown JSON NOT NULL, 
	explanation TEXT NOT NULL, 
	timeline JSON NOT NULL, 
	affected_users_count INTEGER NOT NULL, 
	nearest_user_km FLOAT, 
	pm25_peak FLOAT, 
	pm10_peak FLOAT, 
	wind_alignment VARCHAR(32) NOT NULL, 
	detected_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	updated_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	resolved_at TIMESTAMP WITH TIME ZONE, 
	data_quality_status VARCHAR(32) NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(primary_sensor_id) REFERENCES synthetic_sensors (id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS ix_incidents_district_id ON incidents (district_id);

CREATE INDEX IF NOT EXISTS ix_incidents_status_sev ON incidents (status, severity_level);

CREATE TABLE IF NOT EXISTS anomalies (
	id VARCHAR(64) NOT NULL, 
	sensor_id VARCHAR(64) NOT NULL, 
	incident_id VARCHAR(64), 
	parameter VARCHAR(16) NOT NULL, 
	measured_value FLOAT NOT NULL, 
	baseline_value FLOAT, 
	anomaly_score FLOAT NOT NULL, 
	classification VARCHAR(32) NOT NULL, 
	execution_mode VARCHAR(64) NOT NULL, 
	feature_values JSON NOT NULL, 
	explanation TEXT NOT NULL, 
	detected_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(sensor_id) REFERENCES synthetic_sensors (id) ON DELETE CASCADE, 
	FOREIGN KEY(incident_id) REFERENCES incidents (id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS ix_anomalies_sensor_time ON anomalies (sensor_id, detected_at);

CREATE TABLE IF NOT EXISTS notifications (
	id VARCHAR(64) NOT NULL, 
	user_id VARCHAR(64) NOT NULL, 
	sensor_id VARCHAR(64) NOT NULL, 
	incident_id VARCHAR(64) NOT NULL, 
	notification_type VARCHAR(32) NOT NULL, 
	triggering_parameter VARCHAR(16) NOT NULL, 
	triggering_value FLOAT NOT NULL, 
	severity_level INTEGER NOT NULL, 
	severity_label VARCHAR(32) NOT NULL, 
	distance_km FLOAT NOT NULL, 
	neighbourhood VARCHAR(128) NOT NULL, 
	message TEXT NOT NULL, 
	is_read BOOLEAN NOT NULL, 
	created_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(user_id) REFERENCES synthetic_users (id) ON DELETE CASCADE, 
	FOREIGN KEY(sensor_id) REFERENCES synthetic_sensors (id) ON DELETE CASCADE, 
	FOREIGN KEY(incident_id) REFERENCES incidents (id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS ix_notifications_created ON notifications (created_at);

CREATE INDEX IF NOT EXISTS ix_notifications_incident_user ON notifications (incident_id, user_id);

CREATE TABLE IF NOT EXISTS user_read_statuses (
	id SERIAL NOT NULL, 
	notification_id VARCHAR(64) NOT NULL, 
	user_id VARCHAR(64) NOT NULL, 
	read_at TIMESTAMP WITH TIME ZONE NOT NULL, 
	PRIMARY KEY (id), 
	UNIQUE (notification_id), 
	FOREIGN KEY(notification_id) REFERENCES notifications (id) ON DELETE CASCADE, 
	FOREIGN KEY(user_id) REFERENCES synthetic_users (id) ON DELETE CASCADE
);

ALTER TABLE public.fire_observations ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.fire_observations FROM PUBLIC, anon, authenticated;

ALTER TABLE public.historical_editions ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.historical_editions FROM PUBLIC, anon, authenticated;

ALTER TABLE public.live_time_slot_logs ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.live_time_slot_logs FROM PUBLIC, anon, authenticated;

ALTER TABLE public.pipeline_logs ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.pipeline_logs FROM PUBLIC, anon, authenticated;

ALTER TABLE public.simulation_scenarios ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.simulation_scenarios FROM PUBLIC, anon, authenticated;

ALTER TABLE public.simulation_state ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.simulation_state FROM PUBLIC, anon, authenticated;

ALTER TABLE public.synthetic_sensors ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.synthetic_sensors FROM PUBLIC, anon, authenticated;

ALTER TABLE public.synthetic_users ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.synthetic_users FROM PUBLIC, anon, authenticated;

ALTER TABLE public.edition_snapshots ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.edition_snapshots FROM PUBLIC, anon, authenticated;

ALTER TABLE public.environmental_readings ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.environmental_readings FROM PUBLIC, anon, authenticated;

ALTER TABLE public.incidents ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.incidents FROM PUBLIC, anon, authenticated;

ALTER TABLE public.anomalies ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.anomalies FROM PUBLIC, anon, authenticated;

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.notifications FROM PUBLIC, anon, authenticated;

ALTER TABLE public.user_read_statuses ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE public.user_read_statuses FROM PUBLIC, anon, authenticated;
