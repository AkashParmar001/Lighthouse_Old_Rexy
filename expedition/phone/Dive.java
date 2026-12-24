package game.luma.nereus;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.widget.*;
import android.webkit.*;
import android.view.Gravity;
import android.text.InputType;
import java.io.ByteArrayInputStream;

public final class Dive extends Activity {
 private WebView game;
 @Override public void onCreate(Bundle saved){
  super.onCreate(saved);
  lobby();
 }
 private boolean local(String ip){
  String[] parts=ip.split("[.]",-1);
  if(parts.length!=4)return false;
  for(String part:parts)
   if(!part.matches("0|[1-9][0-9]{0,2}")||Integer.parseInt(part)>255)return false;
  int b=Integer.parseInt(parts[1]);
  return parts[0].equals("10")||parts[0].equals("192")&&b==168||
   parts[0].equals("172")&&b>=16&&b<=31;
 }
 private void lobby(){
  LinearLayout box=new LinearLayout(this);
  box.setOrientation(LinearLayout.VERTICAL);
  box.setGravity(Gravity.CENTER);
  box.setPadding(60,30,60,30);
  box.setBackgroundColor(Color.rgb(3,28,42));
  TextView title=new TextView(this);
  title.setText("LUMA   /   THE LAST EXPEDITION");
  title.setTextColor(Color.rgb(105,255,207));
  title.setTextSize(21);
  box.addView(title);
  TextView note=new TextView(this);
  note.setText("Join the host’s trusted Wi-Fi. Enter the laptop’s local IPv4 address. This game uses unencrypted local traffic.");
  note.setPadding(0,30,0,30);
  box.addView(note);
  EditText address=new EditText(this);
  address.setHint("192.168.1.20");
  address.setSingleLine();
  address.setInputType(InputType.TYPE_CLASS_PHONE);
  address.setKeyListener(android.text.method.DigitsKeyListener.getInstance("0123456789."));
  address.setText(getPreferences(0).getString("host",""));
  box.addView(address);
  Button start=new Button(this);
  start.setText("Connect to host");
  box.addView(start);
  start.setOnClickListener(new android.view.View.OnClickListener(){public void onClick(android.view.View v){
   String ip=address.getText().toString().trim();
   if(!local(ip)){address.setError("Use a private IPv4 address");return;}
   getPreferences(0).edit().putString("host",ip).apply();
   connect("http://"+ip+":18815/");
  }});
  setContentView(box);
 }
 private void connect(String base){
  game=new WebView(this);
  WebSettings s=game.getSettings();
  s.setJavaScriptEnabled(true);s.setDomStorageEnabled(true);
  s.setAllowFileAccess(false);s.setAllowContentAccess(false);
  s.setGeolocationEnabled(false);
  game.setWebViewClient(new WebViewClient(){
   @Override public boolean shouldOverrideUrlLoading(WebView w,WebResourceRequest req){
    return !req.getUrl().toString().startsWith(base);
   }
   @Override public WebResourceResponse shouldInterceptRequest(WebView w,WebResourceRequest req){
    String url=req.getUrl().toString();
    if(url.startsWith(base)||url.startsWith("data:")||url.startsWith("blob:"+base))return null;
    return new WebResourceResponse("text/plain","UTF-8",new ByteArrayInputStream(new byte[0]));
   }
  });
  setContentView(game);game.loadUrl(base+"?case=1");
 }
 @Override public void onBackPressed(){
  if(game==null){super.onBackPressed();return;}
  lobby();game.destroy();game=null;
 }
 @Override public void onDestroy(){if(game!=null)game.destroy();super.onDestroy();}
}
