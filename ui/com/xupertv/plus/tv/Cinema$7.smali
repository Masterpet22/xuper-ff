.class Lcom/xupertv/plus/tv/Cinema$7;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema;->nextGuide()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/Cinema;

.field private final synthetic val$country:Ljava/lang/String;

.field private final synthetic val$id:I

.field private final synthetic val$off:I

.field private final synthetic val$policy:Lorg/json/JSONObject;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema;Ljava/lang/String;ILorg/json/JSONObject;I)V
    .locals 0

    .line 465
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$7;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iput-object p2, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$country:Ljava/lang/String;

    iput p3, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$off:I

    iput-object p4, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$policy:Lorg/json/JSONObject;

    iput p5, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$id:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;
    .locals 0

    .line 465
    iget-object p0, p0, Lcom/xupertv/plus/tv/Cinema$7;->this$0:Lcom/xupertv/plus/tv/Cinema;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 466
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 467
    :try_start_0
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$7;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-object v1, v1, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$country:Ljava/lang/String;

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$off:I

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$policy:Lorg/json/JSONObject;

    invoke-virtual {v1, v2, v3, v4}, Lcom/xupertv/plus/tv/NativeTvController;->ffGuidePage(Ljava/lang/String;ILorg/json/JSONObject;)Lorg/json/JSONArray;

    move-result-object v1

    const/4 v2, 0x0

    :goto_0
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-lt v2, v3, :cond_0

    goto :goto_1

    :cond_0
    sget-object v3, Lcom/xupertv/plus/tv/TvItem;->Companion:Lcom/xupertv/plus/tv/TvItem$a;

    invoke-virtual {v1, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    invoke-virtual {v3, v4}, Lcom/xupertv/plus/tv/TvItem$a;->a(Lorg/json/JSONObject;)Lcom/xupertv/plus/tv/TvItem;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :catch_0
    move-exception v1

    .line 468
    :goto_1
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$7;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v2, Lcom/xupertv/plus/tv/Cinema$7$1;

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema$7;->val$id:I

    invoke-direct {v2, p0, v3, v0}, Lcom/xupertv/plus/tv/Cinema$7$1;-><init>(Lcom/xupertv/plus/tv/Cinema$7;ILjava/util/ArrayList;)V

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 476
    return-void
.end method
