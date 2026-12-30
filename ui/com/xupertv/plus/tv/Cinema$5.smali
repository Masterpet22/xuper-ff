.class Lcom/xupertv/plus/tv/Cinema$5;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema;->art(Ljava/lang/String;)Landroid/graphics/Bitmap;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/Cinema;

.field private final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema;Ljava/lang/String;)V
    .locals 0

    .line 316
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iput-object p2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;
    .locals 0

    .line 316
    iget-object p0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 11

    .line 317
    nop

    .line 319
    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Ljava/net/URL;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v1

    check-cast v1, Ljava/net/HttpURLConnection;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    const/16 v2, 0x1130

    :try_start_1
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v2, 0x157c

    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 320
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v2

    const/16 v3, 0xc8

    if-ne v2, v3, :cond_15

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result v2
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    const v3, 0x4c4b40

    if-le v2, v3, :cond_0

    goto/16 :goto_6

    .line 321
    :cond_0
    :try_start_2
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v2
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :try_start_3
    new-instance v4, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v4}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 322
    const/16 v5, 0x4000

    :try_start_4
    new-array v5, v5, [B

    .line 323
    :goto_0
    invoke-virtual {v2, v5}, Ljava/io/InputStream;->read([B)I

    move-result v6

    const/4 v7, 0x0

    if-gtz v6, :cond_c

    .line 324
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    new-instance v5, Landroid/graphics/BitmapFactory$Options;

    invoke-direct {v5}, Landroid/graphics/BitmapFactory$Options;-><init>()V

    const/4 v6, 0x1

    iput-boolean v6, v5, Landroid/graphics/BitmapFactory$Options;->inJustDecodeBounds:Z

    array-length v8, v3

    invoke-static {v3, v7, v8, v5}, Landroid/graphics/BitmapFactory;->decodeByteArray([BIILandroid/graphics/BitmapFactory$Options;)Landroid/graphics/Bitmap;

    .line 325
    iget v8, v5, Landroid/graphics/BitmapFactory$Options;->outWidth:I

    if-lez v8, :cond_9

    iget v8, v5, Landroid/graphics/BitmapFactory$Options;->outHeight:I

    if-gtz v8, :cond_1

    goto :goto_3

    .line 326
    :cond_1
    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-boolean v8, v8, Lcom/xupertv/plus/tv/Cinema;->light:Z

    if-eqz v8, :cond_3

    iget v8, v5, Landroid/graphics/BitmapFactory$Options;->outWidth:I

    iget v9, v5, Landroid/graphics/BitmapFactory$Options;->outHeight:I

    if-le v8, v9, :cond_2

    const/16 v8, 0x348

    goto :goto_1

    :cond_2
    const/16 v8, 0x1b0

    goto :goto_1

    :cond_3
    iget v8, v5, Landroid/graphics/BitmapFactory$Options;->outWidth:I

    iget v9, v5, Landroid/graphics/BitmapFactory$Options;->outHeight:I

    if-le v8, v9, :cond_4

    const/16 v8, 0x56e

    goto :goto_1

    :cond_4
    const/16 v8, 0x352

    .line 327
    :goto_1
    iput v6, v5, Landroid/graphics/BitmapFactory$Options;->inSampleSize:I

    :goto_2
    iget v6, v5, Landroid/graphics/BitmapFactory$Options;->outWidth:I

    iget v9, v5, Landroid/graphics/BitmapFactory$Options;->outHeight:I

    invoke-static {v6, v9}, Ljava/lang/Math;->max(II)I

    move-result v6

    iget v9, v5, Landroid/graphics/BitmapFactory$Options;->inSampleSize:I

    div-int/2addr v6, v9

    if-gt v6, v8, :cond_8

    .line 328
    iput-boolean v7, v5, Landroid/graphics/BitmapFactory$Options;->inJustDecodeBounds:Z

    sget-object v6, Landroid/graphics/Bitmap$Config;->RGB_565:Landroid/graphics/Bitmap$Config;

    iput-object v6, v5, Landroid/graphics/BitmapFactory$Options;->inPreferredConfig:Landroid/graphics/Bitmap$Config;

    .line 329
    array-length v6, v3

    invoke-static {v3, v7, v6, v5}, Landroid/graphics/BitmapFactory;->decodeByteArray([BIILandroid/graphics/BitmapFactory$Options;)Landroid/graphics/Bitmap;

    move-result-object v3

    if-eqz v3, :cond_5

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-object v5, v5, Lcom/xupertv/plus/tv/Cinema;->cache:Landroid/util/LruCache;

    iget-object v6, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-virtual {v5, v6, v3}, Landroid/util/LruCache;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 330
    :cond_5
    :try_start_5
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    if-eqz v2, :cond_6

    :try_start_6
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 331
    :cond_6
    if-eqz v1, :cond_7

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_7
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    goto/16 :goto_9

    .line 327
    :cond_8
    :try_start_7
    iget v6, v5, Landroid/graphics/BitmapFactory$Options;->inSampleSize:I

    mul-int/lit8 v6, v6, 0x2

    iput v6, v5, Landroid/graphics/BitmapFactory$Options;->inSampleSize:I
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    goto :goto_2

    .line 330
    :cond_9
    :goto_3
    :try_start_8
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    if-eqz v2, :cond_a

    :try_start_9
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    .line 331
    :cond_a
    if-eqz v1, :cond_b

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_b
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 325
    return-void

    .line 323
    :cond_c
    :try_start_a
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v8
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_0

    add-int/2addr v8, v6

    if-le v8, v3, :cond_f

    .line 330
    :try_start_b
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_1

    if-eqz v2, :cond_d

    :try_start_c
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_2

    .line 331
    :cond_d
    if-eqz v1, :cond_e

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_e
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 323
    return-void

    :cond_f
    :try_start_d
    invoke-virtual {v4, v5, v7, v6}, Ljava/io/ByteArrayOutputStream;->write([BII)V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_0

    goto/16 :goto_0

    .line 330
    :catchall_0
    move-exception v0

    :try_start_e
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V

    throw v0
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_1

    :catchall_1
    move-exception v3

    if-nez v0, :cond_10

    move-object v0, v3

    goto :goto_4

    :cond_10
    if-eq v0, v3, :cond_11

    :try_start_f
    invoke-virtual {v0, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_11
    :goto_4
    if-eqz v2, :cond_12

    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    :cond_12
    throw v0
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_2

    :catchall_2
    move-exception v2

    if-eqz v0, :cond_13

    if-eq v0, v2, :cond_14

    :try_start_10
    invoke-virtual {v0, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    goto :goto_5

    :cond_13
    move-object v0, v2

    :cond_14
    :goto_5
    throw v0
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_10} :catch_0
    .catchall {:try_start_10 .. :try_end_10} :catchall_3

    .line 331
    :cond_15
    :goto_6
    if-eqz v1, :cond_16

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_16
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 320
    return-void

    .line 331
    :catchall_3
    move-exception v0

    goto :goto_7

    :catch_0
    move-exception v0

    move-object v0, v1

    goto :goto_8

    :catchall_4
    move-exception v1

    move-object v10, v1

    move-object v1, v0

    move-object v0, v10

    :goto_7
    if-eqz v1, :cond_17

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_17
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v2, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v2, p0, v3}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    throw v0

    :catch_1
    move-exception v1

    :goto_8
    if-eqz v0, :cond_18

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_18
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$5$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$5;->val$url:Ljava/lang/String;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/Cinema$5$1;-><init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V

    :goto_9
    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 332
    return-void
.end method
