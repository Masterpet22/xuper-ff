.class Lcom/xupertv/plus/tv/FastTV$1;
.super Ljava/lang/Object;
.source "FastTV.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/FastTV;->starting(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field private final synthetic val$h:Lcom/xupertv/plus/tv/MainActivity;

.field private final synthetic val$s:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

.field private final synthetic val$saved:I


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;I)V
    .locals 0

    .line 29
    iput-object p1, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$h:Lcom/xupertv/plus/tv/MainActivity;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$s:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    iput p3, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$saved:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 7

    .line 30
    iget-object v0, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$h:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$s:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    invoke-static {v0, v1}, Lcom/xupertv/plus/tv/FastTV;->access$11(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/xupertv/plus/tv/FastTV;->access$12()Lcom/xupertv/plus/tv/FastTV;

    move-result-object v0

    if-nez v0, :cond_0

    iget-object v1, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$h:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v2, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$s:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    iget v4, p0, Lcom/xupertv/plus/tv/FastTV$1;->val$saved:I

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v3, 0x1

    invoke-static/range {v1 .. v6}, Lcom/xupertv/plus/tv/FastTV;->access$13(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZIII)Z

    .line 31
    :cond_0
    return-void
.end method
