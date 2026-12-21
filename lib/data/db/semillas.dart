/// Procedimientos incluidos desde el esquema 2. Los usan la base nueva y la
/// migración. Publicado, no se edita: una lista posterior va en otra constante.
///
/// No traen intervalos: las cifras exigen citar su fuente. Los identificadores
/// son fijos para que dos teléfonos no los dupliquen al sincronizar.
const procedimientosV2 = '''
INSERT INTO procedures(id, code, name, "action", applies_when, is_safety, is_builtin, created_at, updated_at, hlc, device_id) VALUES
 ('sistema.engine_oil.inspect','engine_oil','Nivel de aceite','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.engine_oil.replace','engine_oil','Aceite de motor','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.oil_filter.replace','oil_filter','Filtro de aceite','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.air_filter.clean','air_filter','Filtro de aire','clean',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.air_filter.replace','air_filter','Filtro de aire','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.spark_plug.inspect','spark_plug','Bujía','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.spark_plug.replace','spark_plug','Bujía','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.valves.adjust','valves','Holgura de válvulas','adjust',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.fuel_filter.replace','fuel_filter','Filtro de combustible','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.carburetor.clean','carburetor','Carburador','clean','fuel_system=carburetor',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.coolant.replace','coolant','Refrigerante','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.clutch.adjust','clutch','Embrague','adjust',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.cables.lubricate','cables','Guayas','lubricate',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain.lubricate','chain','Cadena','lubricate','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain.adjust','chain','Cadena','adjust','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain_kit.replace','chain_kit','Kit de arrastre','replace','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.drive_belt.inspect','drive_belt','Correa de transmisión','inspect','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.drive_belt.replace','drive_belt','Correa de transmisión','replace','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.gear_oil.replace','gear_oil','Aceite de transmisión','replace','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_front.inspect','brake_front','Freno delantero','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_front.replace','brake_front','Pastillas o bandas delanteras','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_rear.inspect','brake_rear','Freno trasero','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_rear.replace','brake_rear','Pastillas o bandas traseras','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_fluid.replace','brake_fluid','Líquido de frenos','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tires.inspect','tires','Presión y desgaste de llantas','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tire_front.replace','tire_front','Llanta delantera','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tire_rear.replace','tire_rear','Llanta trasera','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.wheel_bearings.inspect','wheel_bearings','Rodamientos de rueda','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.steering.adjust','steering','Dirección','adjust',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.suspension.inspect','suspension','Suspensión','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.fork_oil.replace','fork_oil','Aceite de suspensión delantera','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.battery.inspect','battery','Batería','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.battery.replace','battery','Batería','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.lights.inspect','lights','Luces y pito','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.bolts.inspect','bolts','Tornillería','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema')
''';
