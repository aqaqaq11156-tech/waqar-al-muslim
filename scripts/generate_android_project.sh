var savedLat=getStore('waqar_lat','');
var savedLng=getStore('waqar_lng','');
var savedCity=getStore('waqar_city','');
var hasSaved=(savedLat!=='' && savedLng!=='');
var userLat=hasSaved?parseFloat(savedLat):35.5559;
var userLng=hasSaved?parseFloat(savedLng):6.1741;
var userCity=savedCity;

function updateLocLabel(){
  var t=document.getElementById('locTitle');
  var s=document.getElementById('locSub');
  if(hasSaved){
    t.textContent=userCity ? ('الموقع: '+userCity) : 'تم تحديد موقعك (GPS)';
    s.textContent=userLat.toFixed(3)+', '+userLng.toFixed(3)+' • التوقيت المحلي التلقائي';
  }else{
    t.textContent='الموقع: افتراضي (باتنة)';
    s.textContent='فعّل GPS من شريط الهاتف ثم اضغط التحديث';
  }
}

window.onNativeLocation=function(lat,lng,city){
  userLat=lat; userLng=lng; hasSaved=true;
  if(city) userCity=city;
  setStore('waqar_lat',lat); setStore('waqar_lng',lng);
  if(city) setStore('waqar_city',city);
  updateLocLabel(); renderGates(); scheduleAll();
};
