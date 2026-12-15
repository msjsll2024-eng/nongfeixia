<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">任务管理</div>
        <div class="page-sub">对平台所有任务订单进行查看、状态调整、验收、删除等操作；3 类订单（定向/一口价/竞价）</div>
      </div>
      <div class="flex" style="gap:10px;">
        <el-button type="primary" :icon="Plus" @click="openCreate()">新增订单</el-button>
        <el-button :icon="Refresh" @click="load">刷新</el-button>
      </div>
    </div>

    <div class="card mb-20">
      <el-form :inline="true" :model="query" size="default">
        <el-form-item label="关键字">
          <el-input v-model="query.keyword" placeholder="订单号/地点/作物" clearable style="width:260px;" @keyup.enter="load(1)" />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="query.order_type" clearable placeholder="全部" style="width:160px" @change="load(1)">
            <el-option label="定向订单" value="dispatch" />
            <el-option label="一口价订单" value="rush" />
            <el-option label="竞价订单" value="quote" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" placeholder="全部" clearable style="width:160px" @change="load(1)">
            <el-option v-for="s in STATUS_OPTIONS" :key="s.value" :label="s.label" :value="s.value" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load(1)">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </div>

    <div class="card">
      <el-table :data="visibleRows" style="width:100%" :loading="loading" row-key="id">
        <el-table-column label="类型" width="110">
          <template #default="{ row }">
            <el-tag :type="typeOf(row).type" effect="light" size="small">{{ typeOf(row).label }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="id" label="订单号" width="190">
          <template #default="{ row }"><span class="mono">{{ row.id }}</span></template>
        </el-table-column>
        <el-table-column prop="service_type" label="服务" width="90" />
        <el-table-column prop="crop" label="作物" width="80" />
        <el-table-column label="地点" min-width="180">
          <template #default="{ row }">{{ row.location_name || '-' }}</template>
        </el-table-column>
        <el-table-column prop="acreage" label="面积(亩)" width="100" align="right" />
        <el-table-column label="金额" width="110" align="right">
          <template #default="{ row }"><span class="price">{{ fmtMoney(row.selected_quote_price ?? row.price) }}</span></template>
        </el-table-column>
        <el-table-column label="需求方" width="150">
          <template #default="{ row }">
            <el-tag v-if="isOfficial(row)" type="info" effect="plain" size="small">官方发布</el-tag>
            <div class="user" v-else>
              <el-avatar :size="28">{{ (creatorLabel(row) || 'C')[0] }}</el-avatar>
              <span>{{ creatorLabel(row) }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="飞手" width="170">
          <template #default="{ row }">
            <div class="user" v-if="row.pilot_name">
              <el-avatar :size="28">{{ row.pilot_name?.[0] || 'P' }}</el-avatar>
              <div class="user-info">
                <div>{{ row.pilot_name }}</div>
                <div class="org-tag">{{ row.pilot_organization || '个体飞手' }}</div>
              </div>
            </div>
            <el-tag v-else type="info" effect="plain" size="small">未接单</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="110">
          <template #default="{ row }">
            <el-tag :type="findStatus(row.status).type" effect="light" size="small">{{ findStatus(row.status).label }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" width="160">
          <template #default="{ row }">{{ formatDate(row.created_at) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="320" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openDetail(row)">详情</el-button>
            <el-button link type="primary" size="small" @click="openCreate(row)">编辑</el-button>
            <el-button v-if="canAdjustStatus(row)" link type="primary" size="small" @click="openStatus(row)">调状态</el-button>
            <el-button link type="success" size="small" v-if="row.status==='pending_acceptance'" @click="acceptPass(row)">验收通过</el-button>
            <el-popconfirm title="确认删除该任务？" @confirm="remove(row)">
              <template #reference>
                <el-button link type="danger" size="small">删除</el-button>
              </template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager">
        <el-pagination layout="total, sizes, prev, pager, next, jumper" background
          :current-page="query.page" :page-size="query.pageSize"
          :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" />
      </div>
    </div>

    <el-dialog v-model="detailOpen" width="860px" :title="`任务详情 · ${detail?.id || ''}`">
      <template v-if="detail">
        <div style="display:flex; gap:8px; margin-bottom:12px;">
          <el-tag :type="findStatus(detail.status).type" effect="light">{{ findStatus(detail.status).label }}</el-tag>
          <el-tag :type="typeOf(detail).type" effect="dark">{{ typeOf(detail).label }}</el-tag>
          <el-tag v-if="Number(detail.featured)===1" type="warning" effect="plain">🎯 定向推荐</el-tag>
        </div>
        <el-descriptions :column="2" border size="default" class="mb-12">
          <el-descriptions-item label="订单号" :span="2"><span class="mono">{{ detail.id }}</span></el-descriptions-item>
          <el-descriptions-item label="服务类型">{{ detail.service_type }}</el-descriptions-item>
          <el-descriptions-item label="作物">{{ detail.crop || '-' }}</el-descriptions-item>
          <el-descriptions-item label="面积">{{ detail.acreage }} 亩</el-descriptions-item>
          <el-descriptions-item :label="orderTypeLabel(detail).type==='quote' ? '指导价' : (orderTypeLabel(detail).type==='rush' ? '一口价' : '指派价')">
            <span class="price">{{ fmtMoney(detail.price) }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="地点" :span="2">{{ detail.location_name || '-' }}</el-descriptions-item>
          <el-descriptions-item label="需求方">
            <template v-if="isOfficial(detail)">官方发布</template>
            <template v-else>{{ creatorLabel(detail) }} (ID:{{ detail.customer_id }})</template>
          </el-descriptions-item>
          <el-descriptions-item label="飞手">
            <template v-if="detail.pilot_name">
              {{ detail.pilot_name }}{{ detail.pilot_id ? ` (ID:${detail.pilot_id})` : '' }}
              <el-tag size="small" :type="detail.pilot_organization ? '' : 'info'" effect="plain" style="margin-left:6px;">
                {{ detail.pilot_organization || '个体飞手' }}
              </el-tag>
            </template>
            <span v-else>未接单</span>
          </el-descriptions-item>
          <el-descriptions-item label="报价数量">{{ detail.quotes_count || 0 }}</el-descriptions-item>
          <el-descriptions-item label="中标金额"><span class="price">{{ fmtMoney(detail.selected_quote_price) }}</span></el-descriptions-item>
          <el-descriptions-item label="任务描述" :span="2"><p style="margin:0; color:var(--text-sub)">{{ detail.note || '—' }}</p></el-descriptions-item>
          <el-descriptions-item label="客户要求" :span="2"><p style="margin:0; color:var(--text-sub)">{{ detail.customer_requirement || '—' }}</p></el-descriptions-item>
          <el-descriptions-item label="位置" :span="2">
            <span v-if="detail.location_markers || detail.location_polygons">
              <span v-if="detail.location_markers">标记点 {{ JSON.parse(detail.location_markers).length }} 个</span>
              <span v-if="detail.location_polygons">，区域 {{ JSON.parse(detail.location_polygons).length }} 个</span>
            </span>
            <span v-else>—</span>
          </el-descriptions-item>
        </el-descriptions>
        <template v-if="showPilotSection">
        <div class="card-title" style="margin-top:10px;">
          <span v-if="orderTypeLabel(detail).type==='rush'">愿意接单的飞手 ({{ detail.quotes?.length || 0 }})</span>
          <span v-else-if="orderTypeLabel(detail).type==='quote'">报价列表 ({{ detail.quotes?.length || 0 }})</span>
          <span v-else>指派飞手信息</span>
        </div>
        <el-table v-if="orderTypeLabel(detail).type==='dispatch'" :data="dispatchPilotList" size="small">
          <el-table-column label="飞手姓名" prop="name" width="160" />
          <el-table-column label="飞手ID" prop="id" width="120">
            <template #default="{ row }"><span class="mono">{{ row.id }}</span></template>
          </el-table-column>
          <el-table-column label="所属组织" prop="organization">
            <template #default="{ row }">
              <el-tag v-if="row.organization" size="small" effect="plain">{{ row.organization }}</el-tag>
              <span v-else style="color:#999;">个体飞手</span>
            </template>
          </el-table-column>
          <el-table-column label="指派价" width="120" align="right">
            <template #default="{ row }"><span class="price">{{ fmtMoney(row.price) }}</span></template>
          </el-table-column>
          <el-table-column label="状态" width="100">
            <template #default="{ row }">
              <el-tag v-if="row.status==='completed'" type="success" size="small">已完成</el-tag>
              <el-tag v-else-if="row.status==='working'" type="primary" size="small">作业中</el-tag>
              <el-tag v-else-if="row.status==='pending_acceptance'" type="warning" size="small">待验收</el-tag>
              <el-tag v-else type="info" size="small">{{ findStatus(row.status).label }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="指派时间" width="160" align="center">
            <template #default="{ row }">{{ formatDate(detail.created_at) }}</template>
          </el-table-column>
        </el-table>
        <el-table v-else :data="detail.quotes || []" size="small">
          <el-table-column label="编号" prop="id" width="120"><template #default="{ row }"><span class="mono">{{ orderTypeLabel(detail).type==='rush' ? `A-${String(row.id).padStart(6,'0')}` : `Q-${String(row.id).padStart(6,'0')}` }}</span></template></el-table-column>
          <el-table-column label="飞手" prop="pilot_name" width="150" />
          <el-table-column v-if="orderTypeLabel(detail).type==='quote'" label="单价(元/亩)" align="right" width="120">
            <template #default="{ row }">{{ Number(detail.acreage)>0 ? (Number(row.price)/Number(detail.acreage)).toFixed(2) : '-' }}</template>
          </el-table-column>
          <el-table-column label="金额" width="110" align="right"><template #default="{ row }"><span class="price">{{ fmtMoney(row.price) }}</span></template></el-table-column>
          <el-table-column label="备注" prop="arrival_hint" show-overflow-tooltip />
          <el-table-column label="状态" width="100">
            <template #default="{ row }">
              <el-tag v-if="row.is_won" type="success" effect="dark" size="small">{{ orderTypeLabel(detail).type==='rush' ? '已接单' : '中标' }}</el-tag>
              <el-tag v-else type="info" size="small">{{ orderTypeLabel(detail).type==='rush' ? '待指派' : '未中' }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="报价时间" width="160" align="center">
            <template #default="{ row }">{{ formatDate(row.created_at) }}</template>
          </el-table-column>
          <el-table-column label="操作" width="110">
            <template #default="{ row }">
              <el-button v-if="!row.is_won && (detail.status==='pending_quote' || detail.status==='pending_pickup')" link type="primary" size="small" @click="setWin(row)">{{ orderTypeLabel(detail).type==='rush' ? '指派接单' : '设为中标' }}</el-button>
            </template>
          </el-table-column>
        </el-table>
        </template>

        <template v-if="showPrepSection">
        <div class="card-title" style="margin-top:16px;">
          <span>作业准备配置 ({{ preparations.length }})</span>
          <el-button v-if="!orderLocked" size="small" type="primary" @click="openPrepForm()" style="float:right;">+ 添加准备项</el-button>
        </div>
        <el-table :data="preparations" size="small" v-if="preparations.length">
          <el-table-column label="序号" type="index" width="60" />
          <el-table-column label="准备项名称" prop="title" />
          <el-table-column label="后置检查项" width="360">
            <template #default="{ row }">
              <el-tag v-for="t in row.check_types" :key="t" size="small" effect="plain" style="margin-right:4px; margin-bottom:2px;">{{ CHECK_TYPE_LABELS[t] }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="排序" prop="sort" width="70" align="center" />
          <el-table-column label="创建时间" width="160" align="center">
            <template #default="{ row }">{{ formatDate(row.created_at) }}</template>
          </el-table-column>
          <el-table-column label="完成进度" width="110" align="center">
            <template #default="{ row }">
              <el-tag size="small" :type="row.status===1 ? 'success' : 'info'">{{ row.done_count }}/{{ row.check_types.length }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" :width="orderLocked ? 100 : 180">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="viewPrepRecords(row)" :disabled="!row.records?.length && !row.history?.length">查看记录</el-button>
              <template v-if="!orderLocked">
                <el-button link type="primary" size="small" @click="openPrepForm(row)">编辑</el-button>
                <el-button link type="danger" size="small" @click="removePrep(row)">删除</el-button>
              </template>
            </template>
          </el-table-column>
        </el-table>
        <el-empty v-else description="暂无作业准备项，点击右上角添加" :image-size="80" />

        <el-dialog v-model="prepRecordsOpen" title="作业准备记录" width="640px">
          <div v-if="currentPrep">
            <div style="margin-bottom:16px; font-weight:600;">{{ currentPrep.title }}</div>
            <template v-for="round in prepRounds" :key="round.key">
              <div v-if="round.label" class="prep-round-title">{{ round.label }}</div>
              <div v-for="r in round.records" :key="round.key + '-' + r.id" class="prep-record-item">
                <div class="prep-record-type">
                  <el-tag size="small" :type="r.status===1?'success':'info'">{{ CHECK_TYPE_LABELS[r.check_type] }}</el-tag>
                  <span style="margin-left:10px; font-size:12px; color:#999;">{{ formatDate(r.created_at) }}</span>
                </div>
                <div class="prep-record-content">
                  <template v-if="r.check_type==='location'">
                    <div>📍 {{ r.result.address || '已定位' }}</div>
                    <div v-if="r.result.latitude" style="font-size:12px; color:#666; margin-top:4px;">经度 {{ r.result.longitude }}，纬度 {{ r.result.latitude }}</div>
                  </template>
                  <template v-else-if="['photo','camera','watermark_camera'].includes(r.check_type)">
                    <el-image v-if="r.result.url" :src="fullUrl(r.result.url)" style="width:120px; height:120px; border-radius:8px;" fit="cover" :preview-src-list="[fullUrl(r.result.url)]" />
                    <div v-if="r.check_type==='watermark_camera'" style="font-size:12px; color:#666; margin-top:4px;">已添加水印</div>
                  </template>
                  <template v-else-if="['video','record_video'].includes(r.check_type)">
                    <video v-if="r.result.url" :src="fullUrl(r.result.url)" controls style="width:100%; max-height:300px; border-radius:8px;"></video>
                  </template>
                  <template v-else-if="r.check_type==='voice'">
                    <audio v-if="r.result.url" :src="fullUrl(r.result.url)" controls style="width:100%;"></audio>
                  </template>
                  <template v-else-if="r.check_type==='text'">
                    <div style="background:#f5f7fa; padding:12px; border-radius:8px; font-size:14px;">{{ r.result.text }}</div>
                  </template>
                  <template v-else-if="r.check_type==='notify'">
                    <div>📢 已通知：{{ r.result.targets }}</div>
                  </template>
                  <template v-else-if="r.check_type==='confirm'">
                    <div>✅ {{ r.result.confirmed ? '业主/平台已确认' : '已发送确认请求' }}</div>
                  </template>
                  <div v-else style="color:#999;">无内容</div>
                </div>
              </div>
            </template>
            <el-empty v-if="!prepRounds.length" description="暂无提交记录" :image-size="80" />
          </div>
        </el-dialog>
        </template>

        <template v-if="showAcceptanceSection">
        <div class="card-title" style="margin-top:20px;">
          <span>作业验收</span>
          <el-tag v-if="detail.status==='pending_acceptance'" type="warning" effect="plain" size="small" style="margin-left:8px;">待验收</el-tag>
          <el-tag v-else-if="detail.status==='completed'" type="success" effect="plain" size="small" style="margin-left:8px;">已通过</el-tag>
          <el-tag v-else-if="detail.acceptance && detail.acceptance.result==='fail'" type="danger" effect="plain" size="small" style="margin-left:8px;">未通过</el-tag>
        </div>
        <div v-if="detail.status==='pending_acceptance'" class="acceptance-box">
          <el-descriptions :column="2" border size="small" class="mb-12">
            <el-descriptions-item label="作业面积">{{ detail.acreage }} 亩</el-descriptions-item>
            <el-descriptions-item label="飞手">{{ detail.pilot_name || '-' }}</el-descriptions-item>
            <el-descriptions-item label="提交时间">{{ detail.acceptance ? formatDate(detail.acceptance.created_at) : '-' }}</el-descriptions-item>
            <el-descriptions-item label="当前状态">待验收审查</el-descriptions-item>
          </el-descriptions>
          <div style="display:flex; gap:12px; margin-top:16px;">
            <el-button type="success" @click="onAcceptancePass">通过验收，生成报告</el-button>
            <el-button type="danger" @click="onAcceptanceFail">验收未通过</el-button>
          </div>
        </div>
        <div v-else-if="detail.acceptance && detail.acceptance.result==='fail'" class="acceptance-box">
          <el-alert type="error" :closable="false" show-icon>
            <template #title>验收未通过</template>
            <div>理由：{{ detail.acceptance.comment || '未填写' }}</div>
            <div style="font-size:12px; color:#999; margin-top:4px;">时间：{{ formatDate(detail.acceptance.created_at) }}</div>
          </el-alert>
          <div v-if="detail.status==='acceptance_failed'" style="margin-top:16px;">
            <el-tag type="danger" effect="plain">已退回飞手重新准备作业</el-tag>
          </div>
          <div v-else-if="detail.status==='working'" style="margin-top:16px;">
            <el-tag type="info" effect="plain">飞手已重新作业，再次提交后可重新验收</el-tag>
          </div>
        </div>
        <div v-else-if="detail.status==='completed'" class="acceptance-box">
          <el-alert type="success" :closable="false" show-icon title="验收已通过，作业报告已生成" />
        </div>
        <div v-else class="acceptance-box">
          <el-empty description="飞手尚未提交作业验收" :image-size="80" />
        </div>
        </template>

        <template v-if="showWorkDataSection">
        <div class="card-title" style="margin-top:20px;">
          <span>作业基本数据</span>
          <el-button v-if="!orderLocked" type="primary" size="small" style="margin-left:auto;" @click="openWorkDataForm">+ 添加数据</el-button>
        </div>
        <el-table :data="workDataList" size="small" border>
          <el-table-column label="序号" type="index" width="60" align="center" />
          <el-table-column label="标题" prop="title" show-overflow-tooltip />
          <el-table-column label="类型" width="90" align="center">
            <template #default="{ row }">
              <el-tag v-if="row.data_type==='image'" type="success" size="small">图片</el-tag>
              <el-tag v-else-if="row.data_type==='link'" type="primary" size="small">链接</el-tag>
              <el-tag v-else type="info" size="small">数据</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="内容" min-width="160">
            <template #default="{ row }">
              <el-image v-if="row.data_type==='image'" :src="fullUrl(row.value)" style="width:60px;height:60px;border-radius:6px;" fit="cover" :preview-src-list="[fullUrl(row.value)]" />
              <a v-else-if="row.data_type==='link'" :href="fullUrl(row.value)" target="_blank" style="color:#409eff;">{{ resolveUrl(row.value) }}</a>
              <span v-else style="color:#666; font-size:12px;">{{ row.value }}</span>
            </template>
          </el-table-column>
          <el-table-column label="排序" prop="sort" width="70" align="center" />
          <el-table-column label="时间" width="160" align="center">
            <template #default="{ row }">{{ formatDate(row.created_at) }}</template>
          </el-table-column>
          <el-table-column v-if="!orderLocked" label="操作" width="120" align="center">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="openWorkDataForm(row)">编辑</el-button>
              <el-button link type="danger" size="small" @click="removeWorkData(row)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
        <div v-if="workDataTotal > workDataPageSize" class="pager">
          <el-pagination
            v-model:current-page="workDataPage"
            :page-size="workDataPageSize"
            :total="workDataTotal"
            layout="prev, pager, next"
            small
            @current-change="loadWorkData"
          />
        </div>

        <div class="card-title" style="margin-top:24px;">
          <span>作业飞行轨迹数据 ({{ flightTracksTotal }})</span>
          <div v-if="!orderLocked" style="margin-left:auto; display:flex; gap:8px;">
            <el-upload
              :show-file-list="false"
              accept=".xlsx,.xls,.csv"
              :http-request="onFlightTrackExcelUpload"
            >
              <el-button type="success" size="small">导入 Excel</el-button>
            </el-upload>
            <el-button v-if="flightTracksTotal > 0" type="danger" size="small" @click="clearFlightTracks">清空</el-button>
          </div>
        </div>
        <el-alert
          v-if="!orderLocked"
          type="info" :closable="false" show-icon
          style="margin-bottom:12px;"
          title="Excel 列名需包含：飞行时间、作业地点、植保机名称、作业方式、作业面积、总量(升/公斤)、亩用量(升/公斤/亩)、飞行时长（分:秒）、作业对象、飞手名称、团队名称、地块名称、飞行记录编号、起始电量、结束电量、电池SN、速度、高度、行距、机身码、地块ID"
        />
        <el-table :data="flightTracksList" size="small" border max-height="420">
          <el-table-column label="飞行时间" prop="flight_time" width="200" show-overflow-tooltip />
          <el-table-column label="作业地点" prop="work_location" min-width="140" show-overflow-tooltip />
          <el-table-column label="植保机名称" prop="drone_name" width="110" show-overflow-tooltip />
          <el-table-column label="作业方式" prop="work_method" width="80" align="center" />
          <el-table-column label="作业面积(亩)" prop="acreage" width="100" align="right">
            <template #default="{ row }">{{ row.acreage != null ? Number(row.acreage).toFixed(2) : '-' }}</template>
          </el-table-column>
          <el-table-column label="总量" prop="total_amount" width="90" align="right">
            <template #default="{ row }">{{ row.total_amount != null ? Number(row.total_amount).toFixed(2) : '-' }}</template>
          </el-table-column>
          <el-table-column label="亩用量" prop="dosage_per_mu" width="90" align="right">
            <template #default="{ row }">{{ row.dosage_per_mu != null ? Number(row.dosage_per_mu).toFixed(2) : '-' }}</template>
          </el-table-column>
          <el-table-column label="飞行时长" prop="flight_duration" width="90" align="center" />
          <el-table-column label="作业对象" prop="work_target" width="80" align="center" />
          <el-table-column label="飞手" prop="pilot_name" width="90" />
          <el-table-column label="团队" prop="team_name" width="100" show-overflow-tooltip />
          <el-table-column label="记录编号" prop="record_no" width="140" show-overflow-tooltip />
          <el-table-column label="起始电量" prop="start_battery" width="90" align="center">
            <template #default="{ row }">{{ row.start_battery != null ? row.start_battery + '%' : '-' }}</template>
          </el-table-column>
          <el-table-column label="结束电量" prop="end_battery" width="90" align="center">
            <template #default="{ row }">{{ row.end_battery != null ? row.end_battery + '%' : '-' }}</template>
          </el-table-column>
          <el-table-column label="电池SN" prop="battery_sn" width="130" show-overflow-tooltip />
          <el-table-column label="速度" prop="speed" width="70" align="center" />
          <el-table-column label="高度" prop="altitude" width="70" align="center" />
          <el-table-column label="行距" prop="row_spacing" width="70" align="right">
            <template #default="{ row }">{{ row.row_spacing != null ? Number(row.row_spacing).toFixed(1) : '-' }}</template>
          </el-table-column>
          <el-table-column label="机身码" prop="body_code" width="130" show-overflow-tooltip />
          <el-table-column label="地块ID" prop="field_id" width="100" show-overflow-tooltip />
          <el-table-column v-if="!orderLocked" label="操作" width="70" align="center" fixed="right">
            <template #default="{ row }">
              <el-button link type="danger" size="small" @click="removeFlightTrack(row)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
        <div v-if="flightTracksTotal > flightTracksPageSize" class="pager">
          <el-pagination
            v-model:current-page="flightTracksPage"
            :page-size="flightTracksPageSize"
            :total="flightTracksTotal"
            layout="prev, pager, next"
            small
            @current-change="loadFlightTracks"
          />
        </div>
        </template>

        <el-dialog v-model="workDataFormOpen" :title="workDataForm.id ? '编辑作业数据' : '添加作业数据'" width="520px">
          <el-form label-width="90px">
            <el-form-item label="标题">
              <el-input v-model="workDataForm.title" placeholder="如：作业航迹图" />
            </el-form-item>
            <el-form-item label="类型">
              <el-select v-model="workDataForm.data_type" style="width:100%;">
                <el-option label="图片" value="image" />
                <el-option label="链接" value="link" />
                <el-option label="数据" value="data" />
              </el-select>
            </el-form-item>
            <el-form-item v-if="workDataForm.data_type==='image'" label="上传图片">
              <el-upload
                :show-file-list="false"
                :http-request="onWorkDataUpload"
                accept="image/*"
              >
                <el-button size="small" type="primary">选择图片</el-button>
              </el-upload>
              <el-image v-if="workDataForm.value" :src="fullUrl(workDataForm.value)" style="width:100px;height:100px;margin-top:8px;border-radius:6px;" fit="cover" />
            </el-form-item>
            <el-form-item v-else label="内容">
              <el-input v-model="workDataForm.value" :placeholder="workDataForm.data_type==='link' ? '请输入链接地址' : '请输入数据内容'" type="textarea" :rows="3" />
            </el-form-item>
            <el-form-item label="排序">
              <el-input-number v-model="workDataForm.sort" :min="0" />
            </el-form-item>
          </el-form>
          <template #footer>
            <el-button @click="workDataFormOpen=false">取消</el-button>
            <el-button type="primary" @click="saveWorkData">保存</el-button>
          </template>
        </el-dialog>

        <template v-if="showAcceptanceSection">
        <div class="card-title" style="margin-top:20px;">
          <span>验收记录 ({{ detail.acceptance_list?.length || 0 }})</span>
        </div>
        <el-table v-if="detail.acceptance_list?.length" :data="detail.acceptance_list" size="small" border>
          <el-table-column label="序号" type="index" width="60" align="center" />
          <el-table-column label="结果" width="100" align="center">
            <template #default="{ row }">
              <el-tag v-if="row.result==='pass'" type="success" size="small">通过</el-tag>
              <el-tag v-else type="danger" size="small">未通过</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="原因/备注" show-overflow-tooltip>
            <template #default="{ row }">{{ row.comment || '—' }}</template>
          </el-table-column>
          <el-table-column label="时间" width="170" align="center">
            <template #default="{ row }">{{ formatDate(row.created_at) }}</template>
          </el-table-column>
        </el-table>
        <el-empty v-else description="暂无验收记录" :image-size="60" style="padding:16px 0;" />
        </template>

        <template v-if="showReportSection">
        <div class="card-title" style="margin-top:20px;">
          <span>作业报告</span>
        </div>
        <div v-if="detail.has_report" class="acceptance-box">
          <el-descriptions :column="2" border size="small" class="mb-12">
            <el-descriptions-item label="报告编号">{{ detail.report_no || '-' }}</el-descriptions-item>
            <el-descriptions-item label="订单号">{{ detail.id }}</el-descriptions-item>
          </el-descriptions>
          <el-button type="primary" size="small" @click="goReport">查看作业报告 →</el-button>
        </div>
        <div v-else class="acceptance-box">
          <el-empty description="验收通过后将自动生成作业报告" :image-size="80" />
        </div>
        </template>
      </template>
    </el-dialog>

    <el-dialog v-model="prepFormOpen" width="520px" :title="prepForm.id ? '编辑准备项' : '添加准备项'">
      <el-form label-width="100px">
        <el-form-item label="准备项名称">
          <el-input v-model="prepForm.title" placeholder="例如：确认到达客户指定作业点" />
        </el-form-item>
        <el-form-item label="后置检查项">
          <el-checkbox-group v-model="prepForm.check_types">
            <el-checkbox v-for="(label, key) in CHECK_TYPE_LABELS" :key="key" :value="key" style="width:48%; margin-bottom:8px;">{{ label }}</el-checkbox>
          </el-checkbox-group>
        </el-form-item>
        <el-form-item label="排序">
          <el-input-number v-model="prepForm.sort" :min="0" :max="999" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="prepFormOpen = false">取消</el-button>
        <el-button type="primary" @click="submitPrep">保存</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="statusOpen" width="420px" title="调整任务状态">
      <el-form label-width="100px">
        <el-form-item label="当前状态">
          <el-tag v-if="statusRow" :type="findStatus(statusRow.status).type">{{ findStatus(statusRow.status).label }}</el-tag>
        </el-form-item>
        <el-form-item label="目标状态">
          <el-select v-model="targetStatus" style="width:100%">
            <el-option v-for="s in currentStatusOptions" :key="s.value" :label="s.label" :value="s.value" />
          </el-select>
          <div style="margin-top:6px; font-size:12px; color:var(--text-sub);">
            状态只能按执行进度往后调整；只有“验收失败”允许回退到“待开始”重新执行。
          </div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="statusOpen=false">取消</el-button>
        <el-button type="primary" @click="submitStatus">确认</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="formOpen" width="720px" :title="(editId?'编辑':'新增')+'订单'">
      <el-form :model="form" :rules="formRules" ref="formRef" label-width="100px">
        <el-form-item label="订单号" v-if="editId"><span class="mono">{{ form.id }}</span></el-form-item>
        <el-form-item label="订单类型" prop="order_type">
          <el-radio-group v-model="form.order_type" @change="onTypeChange">
            <el-radio-button value="dispatch">定向订单</el-radio-button>
            <el-radio-button value="rush">一口价</el-radio-button>
            <el-radio-button value="quote">竞价订单</el-radio-button>
          </el-radio-group>
          <div style="font-size:12px; color:var(--text-sub); margin-top:6px;">
            定向：指定飞手 + 平台推荐；一口价：价格固定，飞手直接抢；竞价：飞手报价后农场主选择中标
          </div>
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-select v-model="form.status" style="width:220px">
            <el-option v-for="s in STATUS_OPTIONS" :key="s.value" :label="s.label" :value="s.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="需求方">
          <el-tag v-if="form.creator_type !== 'customer'" type="info" effect="plain">官方发布（平台管理员发布）</el-tag>
          <template v-else>
            <span>{{ form.creator_name || `需求方${form.customer_id}` }}</span>
            <span style="font-size:12px; color:var(--text-sub); margin-left:8px;">由需求方在小程序端发布</span>
          </template>
        </el-form-item>
        <el-form-item label="地点" prop="location_name">
          <el-input v-model="form.location_name" placeholder="具体地块地址" style="width:320px" />
          <el-button size="small" type="primary" plain style="margin-left:8px" @click="locPickerOpen=true">🗺️ 地图选位</el-button>
          <div v-if="form.location_markers || form.location_polygons" style="font-size:12px; color:var(--text-sub); margin-top:4px;">
            <span v-if="form.location_markers">已选标记点 {{ markerCount }} 个</span>
            <span v-if="form.location_polygons"> | 已框选区域 {{ polygonCount }} 个</span>
          </div>
        </el-form-item>
        <el-form-item label="服务类型" prop="service_type">
          <el-select v-model="form.service_type" filterable style="width:200px" placeholder="选择服务类型">
            <el-option v-for="s in services" :key="s.code || s.name" :label="s.name" :value="s.name" />
          </el-select>
        </el-form-item>
        <el-form-item label="作物" prop="crop">
          <el-select v-model="form.crop" filterable style="width:200px" placeholder="选择作物">
            <el-option v-for="c in crops" :key="c.name" :label="c.name" :value="c.name" />
          </el-select>
        </el-form-item>
        <el-form-item label="面积(亩)" prop="acreage">
          <el-input-number v-model="form.acreage" :min="0" :step="1" style="width:200px" />
        </el-form-item>
        <el-form-item label="一口价(元)" :required="form.order_type==='rush'">
          <el-input-number v-model="form.price" :min="0" :disabled="form.order_type==='quote'" :step="10" style="width:200px" />
          <div style="font-size:12px; color:var(--text-sub); margin-left:10px;">竞价订单留空；定向订单可选价格；一口价必填</div>
        </el-form-item>
        <el-form-item label="指派飞手" :required="form.order_type==='dispatch'">
          <el-select v-model="form.pilot_id" filterable style="width:320px" placeholder="当类型为 定向 时选择飞手" :disabled="form.order_type!=='dispatch'">
            <el-option v-for="p in pilots" :key="p.id" :label="`${p.name} (${p.organization || '飞手'}, 评分${p.rating})`" :value="p.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="中标价格" v-if="editId">
          <el-input-number v-model="form.selected_quote_price" :min="0" :step="10" style="width:200px" />
        </el-form-item>
        <el-form-item label="任务描述">
          <el-input v-model="form.note" type="textarea" :rows="2" placeholder="任务简要描述" />
        </el-form-item>
        <el-form-item label="客户要求">
          <el-input v-model="form.customer_requirement" type="textarea" :rows="3" placeholder="客户对于作业精细化的要求，如：喷洒浓度、作业时间、注意事项等" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="formOpen=false">取消</el-button>
        <el-button type="primary" @click="submitForm">保存</el-button>
      </template>
    </el-dialog>

    <LocationPicker v-model="locPickerOpen" :init-markers="form.location_markers" :init-polygons="form.location_polygons" @confirm="onLocConfirm" />
  </div>
</template>
<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue';
import { ElMessage, ElMessageBox, FormInstance } from 'element-plus';
import { Refresh, Plus } from '@element-plus/icons-vue';
import { useRouter } from 'vue-router';
import { OrdersApi, QuotesApi, PilotsApi, CustomersApi, DictsApi, UploadApi } from '@/api';
import { STATUS_OPTIONS, findStatus, formatDate as fmt, fullUrl, resolveUrl } from '@/utils/common';
import LocationPicker from '@/components/LocationPicker.vue';
const formatDate = fmt;
const router = useRouter();

const query = reactive({ page: 1, pageSize: 10, keyword: '', status: '', order_type: '' });
const total = ref(0);
const list = ref<any[]>([]);
const loading = ref(false);

const pilots = ref<any[]>([]);
const customers = ref<any[]>([]);
const services = ref<any[]>([]);
const crops = ref<any[]>([]);
const customerMap = ref<Record<number, any>>({});
const pilotMap = ref<Record<number, any>>({});

const visibleRows = computed(() => {
  if (!query.order_type) return list.value;
  return list.value.filter(r => classifyOrder(r) === query.order_type);
});

function isOfficial(o: any) {
  return String(o?.creator_type || 'admin') !== 'customer';
}
function creatorLabel(o: any) {
  if (isOfficial(o)) return '官方发布';
  return customerMap.value[o.customer_id]?.nickname || o.creator_name || `需求方${o.customer_id || ''}`;
}
function classifyOrder(o: any): string {
  if (!o) return 'quote';
  const hasPilot = Number(o.pilot_id) > 0 || (o.pilot_name && String(o.pilot_name).trim());
  if (hasPilot && Number(o.featured || 0) === 1) return 'dispatch';
  if (typeof o.price === 'number' && Number(o.price) > 0) return 'rush';
  if (!o.price) return 'quote';
  return 'quote';
}
function typeOf(o: any) {
  const t = classifyOrder(o);
  return t === 'dispatch' ? { label: '定向订单', type: 'primary' as any }
    : t === 'rush' ? { label: '一口价', type: 'warning' as any }
    : { label: '竞价订单', type: 'success' as any };
}
function orderTypeLabel(o: any) {
  const t = classifyOrder(o);
  return { type: t, label: typeOf(o).label };
}

async function load(page = query.page) {
  query.page = page;
  loading.value = true;
  try {
    const [orders, pil, cus, svc, crp] = await Promise.all([
      OrdersApi.list({ ...query }),
      PilotsApi.list({ page: 1, pageSize: 500 }),
      CustomersApi.list({ page: 1, pageSize: 500 }),
      DictsApi.services({ page: 1, pageSize: 200 }),
      DictsApi.crops({ page: 1, pageSize: 200 }),
    ]);
    list.value = orders.list || (Array.isArray(orders) ? orders : []);
    total.value = orders.total ?? list.value.length;
    const pl = pil.list || (Array.isArray(pil) ? pil : []);
    const cl = cus.list || (Array.isArray(cus) ? cus : []);
    pilots.value = pl;
    customers.value = cl;
    services.value = Array.isArray(svc) ? svc : svc.list || [];
    crops.value = Array.isArray(crp) ? crp : crp.list || [];
    customerMap.value = Object.fromEntries(cl.map((c: any) => [c.id, c]));
    pilotMap.value = Object.fromEntries(pl.map((p: any) => [p.id, p]));
  } finally { loading.value = false; }
}
function reset() { query.keyword=''; query.status=''; query.order_type=''; load(1); }

const detailOpen = ref(false);
const detail = ref<any>(null);
const preparations = ref<any[]>([]);
const dispatchPilotList = computed(() => {
  if (!detail.value) return [];
  if (detail.value.pilot_name || detail.value.pilot_id) {
    return [{
      name: detail.value.pilot_name || '-',
      id: detail.value.pilot_id || '-',
      organization: detail.value.pilot_organization || '',
      price: detail.value.selected_quote_price ?? detail.value.price ?? 0,
      status: detail.value.status,
    }];
  }
  return [];
});
const CHECK_TYPE_LABELS: Record<string, string> = {
  location: '定位',
  photo: '照片',
  camera: '拍照',
  watermark_camera: '水印拍照',
  video: '视频',
  record_video: '录制视频',
  voice: '语音',
  text: '文本文字',
  notify: '通知',
  confirm: '业主平台确认',
};
async function openDetail(row: any) {
  detail.value = await OrdersApi.detail(row.id);
  preparations.value = await OrdersApi.listPreparations(row.id).catch(() => []);
  workDataPage.value = 1;
  flightTracksPage.value = 1;
  await Promise.all([loadWorkData(), loadFlightTracks()]);
  detailOpen.value = true;
}
const prepFormOpen = ref(false);
const prepForm = reactive<any>({ id: null, title: '', check_types: [], sort: 0 });
const prepRecordsOpen = ref(false);
const currentPrep = ref<any>(null);
const prepRounds = computed(() => {
  const p = currentPrep.value;
  if (!p) return [] as { key: string; label: string; records: any[] }[];
  const rounds: { key: string; label: string; records: any[] }[] = [];
  const cur = p.records || [];
  const his = p.history || [];
  if (cur.length) rounds.push({ key: 'current', label: his.length ? '本次作业记录' : '', records: cur });
  if (his.length) rounds.push({ key: 'history', label: '上一轮（验收失败前）记录', records: his });
  return rounds;
});
function viewPrepRecords(row: any) {
  currentPrep.value = row;
  prepRecordsOpen.value = true;
}
function openPrepForm(row?: any) {
  if (row) {
    prepForm.id = row.id;
    prepForm.title = row.title;
    prepForm.check_types = [...(row.check_types || [])];
    prepForm.sort = row.sort || 0;
  } else {
    prepForm.id = null;
    prepForm.title = '';
    prepForm.check_types = [];
    prepForm.sort = preparations.value.length + 1;
  }
  prepFormOpen.value = true;
}
async function submitPrep() {
  if (!prepForm.title) { ElMessage.warning('请输入准备项名称'); return; }
  const payload = { title: prepForm.title, check_types: prepForm.check_types, sort: prepForm.sort };
  if (prepForm.id) {
    await OrdersApi.updatePreparation(prepForm.id, payload);
    ElMessage.success('已更新');
  } else {
    await OrdersApi.addPreparation(detail.value.id, payload);
    ElMessage.success('已添加');
  }
  prepFormOpen.value = false;
  preparations.value = await OrdersApi.listPreparations(detail.value.id).catch(() => []);
}
async function removePrep(row: any) {
  await ElMessageBox.confirm(`删除准备项「${row.title}」？`, '提示', { type: 'warning' });
  await OrdersApi.removePreparation(row.id);
  ElMessage.success('已删除');
  preparations.value = await OrdersApi.listPreparations(detail.value.id).catch(() => []);
}

const workDataList = ref<any[]>([]);
const workDataTotal = ref(0);
const workDataPage = ref(1);
const workDataPageSize = ref(10);
const workDataFormOpen = ref(false);
const workDataForm = reactive<any>({ id: null, title: '', data_type: 'image', value: '', sort: 0 });

const flightTracksList = ref<any[]>([]);
const flightTracksTotal = ref(0);
const flightTracksPage = ref(1);
const flightTracksPageSize = ref(20);

const orderLocked = computed(() => detail.value?.status === 'completed');

const detailOrderType = computed(() => orderTypeLabel(detail.value).type);
const showPilotSection = computed(() => {
  if (detailOrderType.value === 'dispatch') return true;
  return (detail.value?.quotes?.length || 0) > 0 || !!detail.value?.pilot_id;
});
const showPrepSection = computed(() => {
  if (detailOrderType.value === 'dispatch') return true;
  if (detail.value?.pilot_id) return true;
  return ['pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'acceptance_failed', 'completed'].includes(detail.value?.status || '');
});
const showAcceptanceSection = computed(() => {
  if (['pending_acceptance', 'acceptance_failed', 'completed'].includes(detail.value?.status || '')) return true;
  return !!detail.value?.acceptance;
});
const showWorkDataSection = computed(() => ['pending_acceptance', 'completed'].includes(detail.value?.status || ''));
const showReportSection = computed(() => detail.value?.status === 'completed');

async function loadWorkData() {
  if (!detail.value?.id) return;
  const r = await OrdersApi.listWorkData(detail.value.id, { page: workDataPage.value, pageSize: workDataPageSize.value });
  workDataList.value = r.list || [];
  workDataTotal.value = r.total || 0;
}
function openWorkDataForm(row?: any) {
  if (row) {
    workDataForm.id = row.id;
    workDataForm.title = row.title;
    workDataForm.data_type = row.data_type;
    workDataForm.value = resolveUrl(row.value) || '';
    workDataForm.sort = row.sort || 0;
  } else {
    workDataForm.id = null;
    workDataForm.title = '';
    workDataForm.data_type = 'image';
    workDataForm.value = '';
    workDataForm.sort = 0;
  }
  workDataFormOpen.value = true;
}
async function onWorkDataUpload(option: any) {
  try {
    const d = await UploadApi.upload(option.file, 'work');
    workDataForm.value = d.url;
    ElMessage.success('图片上传成功');
  } catch (e: any) {
    ElMessage.error('上传失败');
  }
}
async function saveWorkData() {
  if (!workDataForm.title) { ElMessage.warning('请填写标题'); return; }
  if (!workDataForm.value) { ElMessage.warning('请填写内容/上传图片'); return; }
  if (workDataForm.id) {
    await OrdersApi.updateWorkData(workDataForm.id, {
      title: workDataForm.title, data_type: workDataForm.data_type,
      value: workDataForm.value, sort: workDataForm.sort,
    });
  } else {
    await OrdersApi.addWorkData(detail.value.id, {
      title: workDataForm.title, data_type: workDataForm.data_type,
      value: workDataForm.value, sort: workDataForm.sort,
    });
  }
  ElMessage.success('已保存');
  workDataFormOpen.value = false;
  await loadWorkData();
}
async function removeWorkData(row: any) {
  await ElMessageBox.confirm(`删除作业数据「${row.title}」？`, '提示', { type: 'warning' });
  await OrdersApi.removeWorkData(row.id);
  ElMessage.success('已删除');
  await loadWorkData();
}
const FLIGHT_TRACK_FIELD_MAP: Record<string, string> = {
  '飞行时间': 'flight_time',
  '作业地点': 'work_location',
  '植保机名称': 'drone_name',
  '作业方式': 'work_method',
  '作业面积': 'acreage',
  '总量(升/公斤)': 'total_amount',
  '亩用量(升/公斤/亩)': 'dosage_per_mu',
  '飞行时长（分:秒）': 'flight_duration',
  '作业对象': 'work_target',
  '飞手名称': 'pilot_name',
  '团队名称': 'team_name',
  '地块名称': 'field_name',
  '飞行记录编号': 'record_no',
  '起始电量': 'start_battery',
  '结束电量': 'end_battery',
  '电池SN': 'battery_sn',
  '速度': 'speed',
  '高度': 'altitude',
  '行距': 'row_spacing',
  '机身码': 'body_code',
  '地块ID': 'field_id',
};
async function loadFlightTracks() {
  if (!detail.value?.id) return;
  const r = await OrdersApi.listFlightTracks(detail.value.id, { page: flightTracksPage.value, pageSize: flightTracksPageSize.value });
  flightTracksList.value = r.list || [];
  flightTracksTotal.value = r.total || 0;
}
async function onFlightTrackExcelUpload(option: any) {
  try {
    const file = option.file;
    const buf = await file.arrayBuffer();
    const XLSX = await import('xlsx');
    const wb = XLSX.read(buf, { type: 'array' });
    const sheet = wb.Sheets[wb.SheetNames[0]];
    const rows = XLSX.utils.sheet_to_json<any>(sheet, { defval: '' });
    if (!rows.length) { ElMessage.warning('Excel 中没有数据'); return; }
    const mapped = rows.map((row) => {
      const obj: any = {};
      for (const [cn, en] of Object.entries(FLIGHT_TRACK_FIELD_MAP)) {
        if (row[cn] !== undefined && row[cn] !== '') obj[en] = row[cn];
      }
      return obj;
    });
    const r = await OrdersApi.batchFlightTracks(detail.value.id, mapped);
    ElMessage.success(`成功导入 ${r.success} 条飞行轨迹数据`);
    flightTracksPage.value = 1;
    await loadFlightTracks();
  } catch (e: any) {
    ElMessage.error('Excel 解析失败：' + (e.message || '未知错误'));
  }
}
async function removeFlightTrack(row: any) {
  await ElMessageBox.confirm('删除该条飞行轨迹？', '提示', { type: 'warning' });
  await OrdersApi.removeFlightTrack(row.id);
  ElMessage.success('已删除');
  await loadFlightTracks();
}
async function clearFlightTracks() {
  await ElMessageBox.confirm('确认清空该订单所有飞行轨迹数据？', '提示', { type: 'warning' });
  await OrdersApi.clearFlightTracks(detail.value.id);
  ElMessage.success('已清空');
  flightTracksPage.value = 1;
  await loadFlightTracks();
}
async function setWin(q: any) {
  const t = orderTypeLabel(detail.value).type;
  const title = t === 'rush' ? `指派该飞手接单？${q.pilot_name}` : `将该报价设为中标？${q.pilot_name} · ${q.price}元`;
  await ElMessageBox.confirm(title, '提示', { type: 'warning' });
  await QuotesApi.win(q.id);
  ElMessage.success(t === 'rush' ? '已指派接单' : '已设为中标');
  detail.value = await OrdersApi.detail(detail.value.id);
  load();
}

const statusOpen = ref(false);
const statusRow = ref<any>(null);
const targetStatus = ref('');
const STATUS_PROGRESS_FLOW = ['pending_review', 'pending_quote', 'pending_pickup', 'platform_guarantee', 'pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'completed'];
function canAdjustStatus(row: any) {
  return row?.status !== 'completed';
}
function getAdjustableStatusOptions(currentStatus: string) {
  const status = String(currentStatus || '').trim();
  if (!status || status === 'completed') return [] as typeof STATUS_OPTIONS;
  const allowed = new Set<string>([status]);
  if (status === 'acceptance_failed') {
    allowed.add('pending_start');
  } else if (status === 'canceled') {
    allowed.add('canceled');
  } else {
    const index = STATUS_PROGRESS_FLOW.indexOf(status);
    if (index >= 0) {
      STATUS_PROGRESS_FLOW.slice(index).forEach((item) => allowed.add(item));
      allowed.add('acceptance_failed');
      allowed.add('canceled');
    }
  }
  return STATUS_OPTIONS.filter((item) => allowed.has(item.value));
}
const currentStatusOptions = computed(() => getAdjustableStatusOptions(statusRow.value?.status || ''));
function openStatus(row: any) {
  if (!canAdjustStatus(row)) return;
  statusRow.value = row;
  const options = getAdjustableStatusOptions(row.status);
  targetStatus.value = options.some((item) => item.value === row.status) ? row.status : (options[0]?.value || '');
  statusOpen.value = true;
}
async function submitStatus() {
  if (!targetStatus.value) {
    ElMessage.warning('请选择目标状态');
    return;
  }
  await OrdersApi.updateStatus(statusRow.value.id, targetStatus.value);
  ElMessage.success('状态已更新');
  statusOpen.value = false;
  load();
  if (detailOpen.value && detail.value?.id === statusRow.value.id) detail.value = await OrdersApi.detail(statusRow.value.id);
}
async function acceptPass(row: any) {
  await ElMessageBox.confirm('确认验收通过？通过后将自动生成作业报告', '验收', { type: 'warning' });
  await OrdersApi.acceptance(row.id, { result: 'pass', remark: '后台一键验收通过' });
  ElMessage.success('已验收通过');
  load();
}
async function onAcceptancePass() {
  if (!detail.value) return;
  try {
    await ElMessageBox.confirm('确认验收通过？通过后将自动生成作业报告', '验收', { type: 'warning' });
    await OrdersApi.acceptance(detail.value.id, { result: 'pass', remark: '后台验收通过' });
    ElMessage.success('已验收通过，作业报告已生成');
    detail.value = await OrdersApi.detail(detail.value.id);
    load();
  } catch {}
}
async function onAcceptanceFail() {
  if (!detail.value) return;
  try {
    const { value } = await ElMessageBox.prompt('请输入验收不通过的理由', '验收未通过', {
      confirmButtonText: '提交',
      cancelButtonText: '取消',
      inputType: 'textarea',
      inputPlaceholder: '请说明验收不通过的原因，将通知飞手重新作业',
      inputValidator: (v: string) => !!v?.trim() || '请输入理由',
    });
    await OrdersApi.acceptance(detail.value.id, { result: 'fail', remark: value });
    ElMessage.success('已提交验收不通过');
    detail.value = await OrdersApi.detail(detail.value.id);
    load();
  } catch {}
}
function goReport() {
  if (!detail.value) return;
  router.push({ path: '/reports', query: { orderId: detail.value.id } });
}
async function remove(row: any) {
  await OrdersApi.remove(row.id);
  ElMessage.success('已删除');
  load();
}

const formOpen = ref(false);
const locPickerOpen = ref(false);
const editId = ref<string | null>(null);
const formRef = ref<FormInstance>();
const form = reactive<any>({
  id: '', customer_id: null, creator_type: 'admin', creator_name: '官方发布',
  location_name: '', service_type: '', crop: '',
  acreage: 10, price: null, order_type: 'quote', pilot_id: null, pilot_name: '',
  status: 'pending_quote', selected_quote_price: null, featured: 0, note: '',
  location_markers: '', location_polygons: '',
  customer_requirement: '',
});

const markerCount = computed(() => {
  if (!form.location_markers) return 0;
  try { return JSON.parse(form.location_markers).length; } catch { return 0; }
});
const polygonCount = computed(() => {
  if (!form.location_polygons) return 0;
  try { return JSON.parse(form.location_polygons).length; } catch { return 0; }
});
const formRules = {
  location_name: [{ required: true, message: '请填写地点' }],
  service_type: [{ required: true, message: '请选择服务类型' }],
  crop: [{ required: true, message: '请选择作物' }],
  status: [{ required: true, message: '请选择状态' }],
  order_type: [{ required: true, message: '请选择订单类型' }],
};
function onTypeChange(val: string) {
  if (val === 'rush' && !form.price) form.price = 0;
  if (val === 'quote') { form.price = null; form.pilot_id = null; form.pilot_name = ''; form.featured = 0; }
  if (val === 'dispatch') form.featured = 1;
}
function onLocConfirm(data: { markers: string; polygons: string; address: string }) {
  form.location_markers = data.markers;
  form.location_polygons = data.polygons;
  if (data.address && !form.location_name) {
    form.location_name = data.address;
  }
}
function openCreate(row?: any) {
  editId.value = row?.id || null;
  const t = classifyOrder(row);
  Object.assign(form, {
    id: row?.id || '',
    customer_id: row?.customer_id ?? null,
    creator_type: row?.creator_type || 'admin',
    creator_name: row?.creator_name || '官方发布',
    location_name: row?.location_name || '',
    service_type: row?.service_type || '',
    crop: row?.crop || '',
    acreage: Number(row?.acreage ?? 10),
    price: (row?.price === null || row?.price === undefined) ? null : Number(row.price),
    order_type: row ? t : 'quote',
    pilot_id: row?.pilot_id || null,
    pilot_name: row?.pilot_name || '',
    status: row?.status || 'pending_quote',
    selected_quote_price: (row?.selected_quote_price === null || row?.selected_quote_price === undefined) ? null : Number(row.selected_quote_price),
    featured: Number(row?.featured || 0),
    note: row?.note || '',
    location_markers: row?.location_markers || '',
    location_polygons: row?.location_polygons || '',
    customer_requirement: row?.customer_requirement || '',
  });
  formOpen.value = true;
}
async function submitForm() {
  await formRef.value?.validate();
  if (form.order_type === 'rush' && (!form.price || Number(form.price) <= 0)) {
    return ElMessage.warning('一口价订单需填写价格');
  }
  if (form.order_type === 'dispatch') {
    form.featured = 1;
    if (!form.pilot_id) return ElMessage.warning('定向订单必须指派飞手');
    const p = pilotMap.value[Number(form.pilot_id)];
    form.pilot_name = p?.name || '';
  } else {
    form.featured = 0;
  }
  const payload: any = {
    customer_id: form.customer_id || null,
    location_name: form.location_name,
    crop: form.crop,
    service_type: form.service_type,
    acreage: form.acreage,
    status: form.status,
    featured: form.featured,
    price: form.order_type === 'quote' ? null : Number(form.price || 0),
    pilot_id: form.pilot_id || null,
    pilot_name: form.pilot_name || '',
    selected_quote_price: form.selected_quote_price ?? null,
    note: form.note || '',
    location_markers: form.location_markers || '',
    location_polygons: form.location_polygons || '',
    customer_requirement: form.customer_requirement || '',
  };
  if (editId.value) await OrdersApi.update(editId.value, payload);
  else await OrdersApi.create(payload);
  ElMessage.success('保存成功');
  formOpen.value = false; load();
}
function fmtMoney(v: any) {
  if (v === undefined || v === null || v === '') return '-';
  const n = Number(v);
  return isNaN(n) ? String(v) : '¥' + n.toFixed(n % 1 === 0 ? 0 : 2);
}
onMounted(load);
</script>
<style lang="scss" scoped>
.mono { font-family:'SFMono-Regular', Menlo, monospace; font-size:12px; color:var(--text-sub); }
.user { display:flex; align-items:center; gap:8px; }
.user-info { display:flex; flex-direction:column; line-height:1.3; }
.org-tag { font-size:11px; color:var(--text-sub); }
.price { color:#ef4444; font-weight:600; }
.pager { padding-top: 16px; display:flex; justify-content:flex-end; }
.mb-12 { margin-bottom: 12px; }
.prep-record-item { margin-bottom:16px; padding:12px; background:#fafbfc; border-radius:8px; border:1px solid #f0f0f0; }
.prep-round-title { margin:16px 0 10px; padding-left:8px; border-left:3px solid #409eff; font-size:13px; font-weight:600; color:#409eff; }
.prep-record-type { display:flex; align-items:center; margin-bottom:10px; }
.prep-record-content { font-size:14px; color:#333; line-height:1.6; }
</style>
