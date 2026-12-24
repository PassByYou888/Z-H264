{ Linux / POSIX console smoke test for Z-H264.
  Encodes 5 synthetic 128x96 frames (YUV420 planar, QP 26) with TH264_Encoder___,
  writes the Annex-B stream to /tmp, decodes it back with TH264Decoder and compares
  the decoded luma plane with the source pattern. Runs three thread modes:
  single thread, fixed 4 slices, AutoThreads. Exit code 0 when all pass. }
program smoke_h264_linux;
{$IFDEF FPC}{$MODE delphi}{$H+}{$ENDIF}
uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes,
  H264.Types, H264.Image_LIB, H264.Parameters, H264.Encoder, H264.dec.Decoder;

const
  W = 128; H = 96; NF = 5;

function RunCase(const tag: string; threadCount: Integer; autoThreads: Boolean): Boolean;
var
  param: TEncodingParameters;
  enc: TH264_Encoder___;
  img: TPlanarImage;
  buf: array of Byte;
  sz: uint32_t;
  fs: TFileStream;
  f, x, y: Integer;
  dec: TH264Decoder;
  pic: TPlanarImage;
  d, diff: Int64;
  avg: Double;
  fn: string;
begin
  Result := False;
  fn := '/tmp/h264_rt_' + tag + '.h264';
  param := TEncodingParameters.Create;
  param.SetStreamParams(W, H, NF, 25.0);
  param.QParam := 26;
  param.ThreadCount := threadCount;
  param.AutoThreads := autoThreads;
  enc := TH264_Encoder___.Create(param);
  img := TPlanarImage.Create(W, H);
  SetLength(buf, W * H * 3);
  fs := TFileStream.Create(fn, fmCreate);
  try
    for f := 0 to NF - 1 do
      begin
        for y := 0 to H - 1 do
          for x := 0 to W - 1 do
            img.plane[0][y * img.stride + x] := Byte((x * 3 + y * 2 + f * 17) and $FF);
        for y := 0 to H div 2 - 1 do
          for x := 0 to W div 2 - 1 do
            begin
              img.plane[1][y * img.stride_c + x] := 128;
              img.plane[2][y * img.stride_c + x] := 128;
            end;
        enc.EncodeFrame(img, @buf[0], sz);
        if sz > 0 then
          fs.WriteBuffer(buf[0], sz);
      end;
    WriteLn(Format('[%s] encoded %d frames, threads=%d workers=%d maxThreads=%d', [tag, NF, enc.ThreadCount, enc.WorkersCreated, enc.MaxThreadCount]));
    WriteLn(Format('[%s] DbgCopy=%.6f DbgHpel=%.6f DbgTail=%.6f', [tag, enc.DbgCopy, enc.DbgHpel, enc.DbgTail]));
  finally
    fs.Free;
    enc.Free;
    img.Free;
    param.Free;
  end;

  dec := TH264Decoder.Create;
  try
    if not dec.DecodeFile(fn) then
      begin
        WriteLn('[', tag, '] decode failed: ', dec.Error);
        Exit;
      end;
    if dec.PictureCount <> NF then
      begin
        WriteLn('[', tag, '] expected ', NF, ' pictures, got ', dec.PictureCount);
        Exit;
      end;
    if (dec.OutputWidth <> W) or (dec.OutputHeight <> H) then
      begin
        WriteLn('[', tag, '] wrong size ', dec.OutputWidth, 'x', dec.OutputHeight);
        Exit;
      end;
    diff := 0; d := 0;
    for f := 0 to NF - 1 do
      begin
        pic := dec.Picture(f);
        for y := 0 to H - 1 do
          for x := 0 to W - 1 do
            begin
              Inc(diff, Abs(Integer(pic.plane[0][y * pic.stride + x]) - Integer(Byte((x * 3 + y * 2 + f * 17) and $FF))));
              Inc(d);
            end;
      end;
    avg := diff / d;
    WriteLn(Format('[%s] decoded ok: %d frames %dx%d, mean|dY|=%.2f, DbgDecode=%.6f', [tag, dec.PictureCount, dec.OutputWidth, dec.OutputHeight, avg, dec.DbgDecode]));
    Result := avg < 40;
  finally
    dec.Free;
  end;
end;

var
  ok: Boolean;
begin
  ok := RunCase('single', 1, False) and RunCase('fixed4', 4, False) and RunCase('auto', 1, True);
  if ok then
    WriteLn('H264 LINUX ROUNDTRIP PASS')
  else
    begin
      WriteLn('H264 LINUX ROUNDTRIP FAIL');
      Halt(1);
    end;
end.