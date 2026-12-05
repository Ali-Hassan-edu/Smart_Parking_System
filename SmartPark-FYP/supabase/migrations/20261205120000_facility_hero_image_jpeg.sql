-- The facility photo ships as a compressed JPEG instead of a 2.3 MB PNG.
update public.facilities
set hero_image_path = 'assets/images/facilities/smartpark_central.jpg'
where hero_image_path = 'assets/images/facilities/smartpark_central.png';
